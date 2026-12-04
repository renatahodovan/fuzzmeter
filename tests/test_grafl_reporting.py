'''Verify GRAFL report rates, repetition summaries, and chart payloads.'''

from __future__ import annotations

import colorsys
import csv
import itertools
import tempfile
import unittest

from dataclasses import replace
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

from fuzzers.afl_grammarinator.run.analysis import collect_rows
from fuzzers.afl_grammarinator.run.reporting import MUTATOR_COLORS, NEUTRAL_COLOR, _color, build_extra_sections
from fuzzmeter.db import DB
from fuzzmeter.reporting.plugin_api import ExtraSection, ReportingContext
from fuzzmeter.reporting.static_report import write_report
from fuzzmeter.reporting.web_payload import serialize_extra_sections, validate_extra_sections
from fuzzmeter.repro.bugs import save_crash_hits
from tests.support.dbs import seeded_run_db


def _context(indexes: tuple[tuple[int, int], tuple[int, int]] = ((1, 2), (1, 2))) -> ReportingContext:
    '''Build a two-repetition, two-window report fixture; tick indexes may differ per repetition.'''
    histories = {}
    for (trial_id, _rep, first_cov, first_emitted), (first_idx, second_idx) in zip(((1, 0, 1, 10), (2, 1, 2, 20)), indexes, strict=True):
        histories[trial_id] = {'points': [
            {
                'idx': first_idx, 'elapsed_s': 60,
                'stats': {'custom_metrics': {
                    'events': {'wrap': {'entries': 2, 'cov_entries': first_cov, 'crashes': 1}},
                    'hangs_total': {'wrap': 1},
                    'grafl_stats': {'wrap': {'emitted': first_emitted, 'discarded': 2, 'new_entries': 2, 'cov_entries': first_cov}},
                    'total_execs': 100,
                    'queue_by_instance': {'default': 2},
                    'stats_by_instance': {'default': {'wrap': 2}},
                }},
            },
            {
                'idx': second_idx, 'elapsed_s': 120,
                'stats': {'custom_metrics': {
                    'events': {'wrap': {'entries': 1, 'cov_entries': 1}},
                    'hangs_total': {'wrap': 2},
                    'grafl_stats': {'wrap': {'emitted': first_emitted + 20, 'discarded': 3, 'new_entries': 3, 'cov_entries': first_cov + 1}},
                    'total_execs': 200,
                    'queue_by_instance': {'default': 1},
                    'stats_by_instance': {'default': {'wrap': 3}},
                }},
            },
        ]}
    return ReportingContext(
        run_id='run', run_dir=Path('/unused'), benchmark='hermes', fuzz_target='parse', fuzzer='grafl',
        trials=[SimpleNamespace(trial_id=1, rep=0), SimpleNamespace(trial_id=2, rep=1)],
        timeseries_by_trial=histories, bugs=[], snapshot_dirs_by_trial={},
    )


def _ratio_context(windows_by_rep: dict[int, list[tuple[int, dict[str, tuple[int, int, int]]]]]) -> ReportingContext:
    '''Build a fixture from (elapsed_s, {mutator: (emitted, discarded, +cov)}) windows of each repetition.'''
    histories = {}
    for rep, windows in windows_by_rep.items():
        total: dict[str, dict[str, int]] = {}
        points = []
        for idx, (elapsed, mutators) in enumerate(windows, start=1):
            stats = {}
            for name, (emitted, discarded, cov) in mutators.items():
                running = total.setdefault(name, {'emitted': 0, 'discarded': 0, 'cov_entries': 0})
                running['emitted'] += emitted
                running['discarded'] += discarded
                running['cov_entries'] += cov
                stats[name] = {**running, 'new_entries': running['cov_entries']}
            points.append({'idx': idx, 'elapsed_s': elapsed, 'stats': {'custom_metrics': {
                'events': {name: {'entries': cov, 'cov_entries': cov} for name, (_, _, cov) in mutators.items()},
                'grafl_stats': stats, 'total_execs': sum(running['emitted'] for running in total.values()),
            }}})
        histories[rep] = {'points': points}
    return ReportingContext(
        run_id='run', run_dir=Path('/unused'), benchmark='hermes', fuzz_target='parse', fuzzer='grafl',
        trials=[SimpleNamespace(trial_id=rep, rep=rep) for rep in windows_by_rep],
        timeseries_by_trial=histories, bugs=[], snapshot_dirs_by_trial={},
    )


def _with_times(context: ReportingContext, windows_by_rep: dict[int, list[dict[str, tuple[int, int]]]]) -> ReportingContext:
    '''Add cumulative time_ms and exec_ms to the GRAFL counters from per-window {mutator: (time_ms, exec_ms)}.'''
    for rep, windows in windows_by_rep.items():
        running: dict[str, list[int]] = {}
        for point, mutators in zip(context.timeseries_by_trial[rep]['points'], windows, strict=True):
            for name, (time_ms, exec_ms) in mutators.items():
                total = running.setdefault(name, [0, 0])
                total[0] += time_ms
                total[1] += exec_ms
                point['stats']['custom_metrics']['grafl_stats'][name].update(time_ms=total[0], exec_ms=total[1])
    return context


def _time_fixture() -> ReportingContext:
    '''Two mutators over two repetitions; mutator a emits too few inputs at 120 s for a +cov/s point.'''
    return _with_times(_ratio_context({
        0: [(60, {'a': (100, 0, 4), 'b': (100, 0, 1)}), (120, {'a': (10, 0, 1), 'b': (100, 0, 2)})],
        1: [(60, {'a': (100, 0, 2), 'b': (100, 0, 2)})],
    }), {
        0: [{'a': (300, 100), 'b': (400, 200)}, {'a': (50, 50), 'b': (100, 100)}],
        1: [{'a': (100, 100), 'b': (600, 200)}],
    })


class GraflReportingTest(unittest.TestCase):
    '''Check exact derived values and chart creation.'''

    def test_known_mutators_have_distinct_colors_and_unknown_ones_a_neutral_color(self) -> None:
        self.assertEqual(len(MUTATOR_COLORS), len(set(MUTATOR_COLORS.values())))
        self.assertEqual(NEUTRAL_COLOR, _color('some_future_mutator'))
        self.assertNotIn(NEUTRAL_COLOR, MUTATOR_COLORS.values())

    def test_mutator_families_share_a_hue_and_differ_in_lightness(self) -> None:
        def hls(name: str) -> tuple[float, float]:
            color = MUTATOR_COLORS[name]
            hue, lightness, _ = colorsys.rgb_to_hls(*(int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)))
            return hue * 360, lightness
        families = (
            ('regenerate_rule', 'regenerate_rare'),
            ('replicate_quantified', 'replicate_with_variation', 'pump_recursion'),
            ('replace_from_pool', 'insert_quantified_from_pool', 'replace_quantifier_from_pool', 'wrap_from_pool'),
            ('swap_local_nodes', 'copy_local_node', 'insert_local_node', 'shuffle_quantifieds', 'merge_names',
             'switch_alternative_keep_children', 'hoist_rule', 'delete_quantified'),
            ('unrestricted_delete', 'unrestricted_hoist_rule'),
        )
        for family in families:
            hues = [hls(name)[0] for name in family]
            lights = [hls(name)[1] for name in family]
            self.assertLess(max(hues) - min(hues), 4, family)
            self.assertEqual(sorted(lights), lights, 'lightness grows in listed order')
            self.assertEqual(len(set(lights)), len(family))
        family_hues = sorted(hls(family[0])[0] for family in families)
        self.assertGreater(min(b - a for a, b in itertools.pairwise(family_hues)), 40)

    def test_interval_rates_and_iqr(self) -> None:
        rows, warnings = collect_rows(_context())
        self.assertEqual([], warnings)
        first = next(row for row in rows if row['rep'] == 0 and row['snapshot'] == 1)
        self.assertEqual(0.5, first['cov_rate'])
        self.assertEqual(1.0, first['exec_share'])
        self.assertEqual(100.0, first['yield'])
        self.assertAlmostEqual(2 / 12, first['discard_rate'])
        second = next(row for row in rows if row['rep'] == 0 and row['snapshot'] == 2)
        self.assertEqual(20, second['emitted'])
        self.assertEqual(1, second['hangs'])

        sections = build_extra_sections(_context())
        valid, warnings = validate_extra_sections(sections)
        self.assertEqual([], warnings)
        self.assertEqual(1, len(valid))
        charts = {chart.id: chart for chart in sections[0].charts}
        self.assertTrue({'cumulative-cov', 'yield', 'exec-share', 'raw-crashes', 'hangs', 'share-yield', 'event-volume'} <= charts.keys())
        first_point = charts['cumulative-cov'].series[0].points[0]
        self.assertEqual((1.5, 1.25, 1.75), (first_point.y, first_point.lo, first_point.hi))

    def test_repetitions_are_aligned_by_elapsed_time_not_snapshot_index(self) -> None:
        # Repetition 0 ticks at odd indexes, repetition 1 at even ones, at the same elapsed times.
        charts = {chart.id: chart for chart in build_extra_sections(_context(((1, 3), (2, 4))))[0].charts}
        cumulative = charts['cumulative-cov'].series[0].points
        self.assertEqual([60, 120], [point.x for point in cumulative])
        self.assertEqual([(1.5, 1.25, 1.75), (2.5, 2.25, 2.75)], [(point.y, point.lo, point.hi) for point in cumulative])
        volume = {series.id: series.points for series in charts['event-volume'].series}['+cov']
        self.assertEqual([60, 120], [point.x for point in volume])
        self.assertEqual([1.5, 1.0], [point.y for point in volume])

    def test_window_without_data_is_missing_not_zero(self) -> None:
        context = _context()
        for trial_id in (1, 2):
            metric = context.timeseries_by_trial[trial_id]['points'][1]['stats']['custom_metrics']
            metric['events'] = {}
            metric['grafl_stats'] = None
            metric['total_execs'] = None
        charts = {chart.id: chart for chart in build_extra_sections(context, min_emitted=1)[0].charts}
        for chart_id in ('cumulative-cov', 'yield', 'exec-share', 'mutator-usefulness-ratio', 'all-entry-share'):
            for series in charts[chart_id].series:
                self.assertEqual([60], [point.x for point in series.points], chart_id)
        rows, _ = collect_rows(context)
        self.assertEqual({None}, {row['emitted'] for row in rows if row['elapsed_s'] == 120})

    def test_ratios_are_pooled_over_repetitions_and_small_denominators_dropped(self) -> None:
        context = _ratio_context({
            0: [(60, {'wrap': (10, 10, 5)}), (120, {'wrap': (20, 0, 2)})],
            1: [(60, {'wrap': (990, 10, 10)}), (120, {'wrap': (20, 0, 0)})],
        })
        charts = {chart.id: chart for chart in build_extra_sections(context, min_emitted=50)[0].charts}
        pooled_yield = charts['yield'].series[0].points
        self.assertEqual([60], [point.x for point in pooled_yield])
        self.assertAlmostEqual(15.0, pooled_yield[0].y)  # 1000 * (5 + 10) / (10 + 990), not the mean of 500 and 10.1
        # Repetition 0 emitted only 10 inputs, so the band comes from repetition 1 alone.
        self.assertAlmostEqual(1000 * 10 / 990, pooled_yield[0].lo)
        self.assertAlmostEqual(1000 * 10 / 990, pooled_yield[0].hi)
        self.assertEqual([60], [point.x for point in charts['exec-share'].series[0].points])
        self.assertNotIn('exec-share-iqr', charts)
        low = {chart.id: chart for chart in build_extra_sections(context, min_emitted=1)[0].charts}
        self.assertEqual([60, 120], [point.x for point in low['yield'].series[0].points])
        self.assertAlmostEqual(1000 * 2 / 40, low['yield'].series[0].points[1].y)

    def test_execution_rate_and_output_share_are_pooled_per_window(self) -> None:
        context = _ratio_context({
            0: [(60, {'wrap': (40, 0, 0), 'pool': (20, 0, 0)}), (120, {'wrap': (100, 0, 0)})],
            1: [(60, {'wrap': (100, 0, 0)}), (120, {'wrap': (10, 0, 0)})],
        })
        # Cumulative executions: repetition 0 runs 120 then 200 more, repetition 1 runs 400 then an unknown amount.
        for rep, totals in {0: [120, 320], 1: [400, None]}.items():
            for point, total in zip(context.timeseries_by_trial[rep]['points'], totals, strict=True):
                point['stats']['custom_metrics']['total_execs'] = total
        charts = {chart.id: chart for chart in build_extra_sections(context, min_emitted=50)[0].charts}
        self.assertEqual('exec-rate', next(iter(charts)))
        rate = charts['exec-rate'].series[0].points
        self.assertEqual([60, 120], [point.x for point in rate])
        self.assertAlmostEqual(2 + 0.25 * (400 / 60 - 2), rate[0].lo)  # linear-interpolated quartiles of 2 and 6.67
        self.assertAlmostEqual(2 + 0.75 * (400 / 60 - 2), rate[0].hi)
        self.assertAlmostEqual((120 / 60 + 400 / 60) / 2, rate[0].y)
        self.assertAlmostEqual(200 / 60, rate[1].y)  # repetition 1 has no execution count in the second window
        share = charts['output-share'].series[0].points
        self.assertEqual([60, 120], [point.x for point in share])
        self.assertAlmostEqual(100 * (60 + 100) / (120 + 400), share[0].y)  # pooled, not the mean of 50 % and 25 %
        self.assertAlmostEqual(31.25, share[0].lo)
        self.assertAlmostEqual(43.75, share[0].hi)
        self.assertAlmostEqual(100 * 100 / 200, share[1].y)

    def test_time_deltas_are_missing_not_zero_without_time_columns(self) -> None:
        rows, _ = collect_rows(_context())
        self.assertEqual({None}, {row[key] for row in rows for key in ('time_ms', 'exec_ms', 'grafl_ms')})
        rows, _ = collect_rows(_time_fixture())
        second = next(row for row in rows if row['rep'] == 0 and row['elapsed_s'] == 120 and row['mutator'] == 'b')
        self.assertEqual((100, 100, 200), (second['time_ms'], second['exec_ms'], second['grafl_ms']))

    def test_time_charts_and_table_are_left_out_without_time_data(self) -> None:
        for context in (_context(), _ratio_context({0: [(60, {'a': (100, 0, 4)})]})):
            charts = {chart.id for chart in build_extra_sections(context)[0].charts}
            self.assertTrue({'yield', 'exec-share'} <= charts)
            self.assertFalse({'time-share', 'cov-per-s', 'time-costs'} & charts)

    def test_time_data_leaves_the_other_charts_unchanged(self) -> None:
        def payload(context: ReportingContext) -> dict[str, dict]:
            charts = {chart['id']: chart for chart in serialize_extra_sections(build_extra_sections(context))[0]['charts']}
            table = charts['mutator-interval-data']
            table['rows'] = [{column['key']: row.get(column['key']) for column in table['columns']} for row in table['rows']]
            return charts
        timed = payload(_time_fixture())
        for chart_id in ('time-share', 'cov-per-s', 'time-costs'):
            timed.pop(chart_id)
        self.assertEqual(payload(_ratio_context({
            0: [(60, {'a': (100, 0, 4), 'b': (100, 0, 1)}), (120, {'a': (10, 0, 1), 'b': (100, 0, 2)})],
            1: [(60, {'a': (100, 0, 2), 'b': (100, 0, 2)})],
        })), timed)

    def test_time_share_and_cov_per_second_are_pooled_per_window(self) -> None:
        charts = {chart.id: chart for chart in build_extra_sections(_time_fixture(), min_emitted=50)[0].charts}
        share = {series.id: [(point.x, point.y, point.lo, point.hi) for point in series.points] for series in charts['time-share'].series}
        # At 60 s: a spends 400 of 1000 ms in repetition 0 and 200 of 1000 in repetition 1, so 600 of 2000 pooled.
        self.assertEqual([60, 120], [x for x, *_ in share['a']])
        for (_, *actual), expected in zip(share['a'] + share['b'], [(30, 25, 35), (100 / 3, 100 / 3, 100 / 3), (70, 65, 75), (200 / 3, 200 / 3, 200 / 3)], strict=True):
            for value, want in zip(actual, expected, strict=True):
                self.assertAlmostEqual(want, value)
        rate = {series.id: series.points for series in charts['cov-per-s'].series}
        # a emitted only 10 inputs at 120 s, below min_emitted, so it has no point there.
        self.assertEqual([60], [point.x for point in rate['a']])
        self.assertAlmostEqual(10, rate['a'][0].y)
        b = rate['b']
        self.assertEqual([60, 120], [point.x for point in b])
        self.assertAlmostEqual(1000 * 3 / 1400, b[0].y)  # pooled, not the median of 1.67 and 2.5
        self.assertAlmostEqual(1000 / 600 + 0.25 * (2.5 - 1000 / 600), b[0].lo)
        self.assertAlmostEqual(1000 / 600 + 0.75 * (2.5 - 1000 / 600), b[0].hi)
        self.assertAlmostEqual(10, b[1].y)
        self.assertEqual('line', charts['cov-per-s'].type)
        self.assertTrue(charts['cov-per-s'].y_scale_switch)
        self.assertEqual(['a', 'b'], [series.id for series in charts['time-share'].series], 'series follow the total +cov order')

    def test_time_table_pools_each_mutator_over_the_run(self) -> None:
        sections = build_extra_sections(_time_fixture())
        chart = {chart.id: chart for chart in sections[0].charts}['time-costs']
        self.assertTrue(chart.wide)
        rows = {row['mutator']: row for row in chart.rows}
        self.assertEqual(['a', 'b'], list(rows))
        # a: 450 ms generating and 250 ms in AFL++ for 210 emitted inputs and 7 +cov entries.
        for name, expected in {'a': (450 / 210, 250 / 210, 100 * 450 / 700, 10.0), 'b': (1100 / 300, 500 / 300, 68.75, 3.125)}.items():
            actual = tuple(rows[name][key] for key in ('time_per_emitted', 'exec_per_emitted', 'time_share', 'cov_per_s'))
            for value, want in zip(actual, expected, strict=True):
                self.assertAlmostEqual(want, value, msg=name)
        valid, warnings = validate_extra_sections(sections)
        self.assertEqual(([], 1), (warnings, len(valid)))

    def test_counter_charts_state_how_repetitions_are_combined(self) -> None:
        charts = {chart.id: chart for chart in build_extra_sections(_context())[0].charts}
        self.assertIn('total over 2 repetitions', charts['raw-crashes'].subtitle)
        self.assertIn('total over 2 repetitions', charts['hangs'].subtitle)
        for chart_id in ('raw-crashes', 'hangs'):
            values = [series.values[0] for series in charts[chart_id].series]
            self.assertTrue(all(float(value).is_integer() for value in values), chart_id)

    def test_bars_and_tables_span_the_whole_row_through_the_chart_spec(self) -> None:
        sections = build_extra_sections(_context())
        payload = {chart['id']: chart for chart in serialize_extra_sections(sections)[0]['charts']}
        self.assertTrue(payload['raw-crashes']['wide'])
        self.assertNotIn('wide', payload['cumulative-cov'])
        self.assertTrue(payload['yield']['y_scale_switch'])
        self.assertNotIn('y_scale_switch', payload['cumulative-cov'])
        wide = {chart.id: chart.wide for chart in sections[0].charts}
        self.assertTrue(wide['raw-crashes'] and wide['hangs'] and wide['mutator-interval-data'] and wide['cov-rate'])
        self.assertFalse(wide['cumulative-cov'])

    def test_share_heatmaps_pool_repetitions_and_report_window_totals(self) -> None:
        context = _ratio_context({
            0: [(60, {'a': (10, 0, 3), 'b': (10, 0, 1)}), (120, {'a': (10, 0, 2), 'b': (10, 0, 0)})],
            1: [(60, {'a': (10, 0, 1), 'b': (10, 0, 3)}), (120, {'a': (10, 0, 0), 'b': (10, 0, 0)})],
        })
        charts = {chart.id: chart for chart in build_extra_sections(context)[0].charts}
        chart = charts['mutator-usefulness-ratio']
        self.assertEqual('heatmap', chart.type)
        cells = {series.id: [(point.x, point.y, point.label) for point in series.points] for series in chart.series}
        self.assertEqual({
            'a': [(60, 50.0, '4 of 8'), (120, 100.0, '2 of 2')],
            'b': [(60, 50.0, '4 of 8'), (120, 0.0, '0 of 2')],
        }, cells)
        self.assertEqual([{'x': 60, 'total': 8}, {'x': 120, 'total': 2}], chart.rows)
        self.assertEqual(['a', 'b'], [series.id for series in chart.series], 'rows follow the total +cov order')
        rate = charts['cov-rate']
        self.assertEqual('heatmap', rate.type)
        # +cov entries over all entries of the mutator; the fixture's new entries are all +cov, so a has 4 of 4 at 60 s.
        self.assertEqual(('4 of 4', 100.0), (rate.series[0].points[0].label, rate.series[0].points[0].y))
        self.assertEqual([{'x': 60, 'total': 8}, {'x': 120, 'total': 2}], rate.rows)

    def test_mutator_series_keep_the_total_cov_order_in_every_chart(self) -> None:
        context = _ratio_context({
            0: [(60, {'a': (100, 0, 1), 'b': (100, 0, 5), 'c': (100, 0, 3)}), (120, {'a': (100, 0, 0), 'b': (100, 0, 2), 'c': (100, 0, 1)})],
            1: [(60, {'a': (100, 0, 0), 'b': (100, 0, 4), 'c': (100, 0, 3)}), (120, {'a': (100, 0, 1), 'b': (100, 0, 3), 'c': (100, 0, 2)})],
        })
        charts = {chart.id: chart for chart in build_extra_sections(context)[0].charts}
        for chart_id in ('cumulative-cov', 'cov-rate', 'yield', 'exec-share', 'share-yield', 'mutator-usefulness-ratio', 'all-entry-share'):
            self.assertEqual(['b', 'c', 'a'], [series.id for series in charts[chart_id].series], chart_id)

    def test_discard_rate_bars_summarize_the_full_run_per_repetition(self) -> None:
        context = _ratio_context({
            0: [(60, {'a': (10, 10, 0), 'b': (50, 0, 0)}), (120, {'a': (10, 0, 0), 'b': (50, 0, 0)})],
            1: [(60, {'a': (30, 10, 0), 'b': (50, 0, 0)})],
        })
        chart = {chart.id: chart for chart in build_extra_sections(context, min_emitted=1)[0].charts}['discard-rate']
        self.assertEqual('hbar', chart.type)
        # a: 10 of 30 attempts discarded in repetition 0 (33.3 percent) and 10 of 40 in repetition 1 (25 percent).
        a = next(series for series in chart.series if series.id == 'a')
        self.assertAlmostEqual((100 / 3 + 25) / 2, a.values[0])
        self.assertAlmostEqual(25 + (100 / 3 - 25) * 0.25, a.points[0].lo)
        self.assertAlmostEqual(25 + (100 / 3 - 25) * 0.75, a.points[0].hi)
        self.assertEqual(['a', 'b'], [series.id for series in chart.series])
        self.assertEqual(0.0, chart.series[1].values[0])

    def test_share_yield_points_carry_iqr_over_repetitions_on_both_axes(self) -> None:
        context = _ratio_context({
            0: [(60, {'a': (60, 0, 6), 'b': (40, 0, 0)})],
            1: [(60, {'a': (30, 0, 3), 'b': (70, 0, 7)})],
        })
        chart = {chart.id: chart for chart in build_extra_sections(context, min_emitted=30)[0].charts}['share-yield']
        points = {series.id: series.points[0] for series in chart.series}
        # Shares per repetition: a = 60 and 30 percent, b = 40 and 70; yields: a = 100 and 100, b = 0 and 100.
        self.assertEqual((45.0, 37.5, 52.5), (points['a'].x, points['a'].x_lo, points['a'].x_hi))
        self.assertEqual((100.0, 100.0, 100.0), (points['a'].y, points['a'].lo, points['a'].hi))
        self.assertEqual((55.0, 47.5, 62.5), (points['b'].x, points['b'].x_lo, points['b'].x_hi))
        self.assertEqual((50.0, 25.0, 75.0), (points['b'].y, points['b'].lo, points['b'].hi))
        self.assertTrue(chart.x_title and chart.y_title)
        serialized = serialize_extra_sections([ExtraSection(id='s', title='s', charts=[chart])])[0]['charts'][0]
        self.assertEqual(37.5, serialized['series'][0]['points'][0]['x_lo'])
        self.assertIn('x_title', serialized)

    def test_counter_bars_are_horizontal_and_sorted_by_value(self) -> None:
        context = _ratio_context({
            0: [(60, {'regenerate_rare': (10, 0, 1), 'regenerate_rule': (10, 0, 1)})],
        })
        for point in context.timeseries_by_trial[0]['points']:
            point['stats']['custom_metrics']['events']['regenerate_rule']['crashes'] = 3
            point['stats']['custom_metrics']['events']['regenerate_rare']['crashes'] = 1
        charts = {chart.id: chart for chart in build_extra_sections(context)[0].charts}
        for chart_id in ('raw-crashes', 'hangs'):
            self.assertEqual('hbar', charts[chart_id].type)
        self.assertEqual([('regenerate_rule', 3), ('regenerate_rare', 1)], [(s.label, s.values[0]) for s in charts['raw-crashes'].series])

    def test_raw_cumulative_events_become_snapshot_deltas(self) -> None:
        context = _context()
        points = context.timeseries_by_trial[1]['points']
        points[0]['stats']['custom_metrics']['raw_events_total'] = {
            'wrap': {'entries': 3, 'cov_entries': 1, 'crashes': 1},
        }
        points[1]['stats']['custom_metrics']['raw_events_total'] = {
            'wrap': {'entries': 5, 'cov_entries': 2, 'crashes': 2},
        }
        rows, _ = collect_rows(context)
        first = next(row for row in rows if row['rep'] == 0 and row['snapshot'] == 1)
        second = next(row for row in rows if row['rep'] == 0 and row['snapshot'] == 2)
        self.assertEqual((3, 1), (first['entries'], first['crashes']))
        self.assertEqual((2, 1, 1), (second['entries'], second['cov_entries'], second['crashes']))

    def test_the_per_snapshot_table_starts_collapsed_and_charts_do_not(self) -> None:
        sections = build_extra_sections(_context())
        payload = {chart['id']: chart for chart in serialize_extra_sections(sections)[0]['charts']}
        self.assertTrue(payload['mutator-interval-data']['collapsed'])
        self.assertEqual([], [chart_id for chart_id, chart in payload.items() if chart.get('collapsed') and chart_id != 'mutator-interval-data'])

    def test_static_csv_preserves_legacy_columns(self) -> None:
        row = {'fuzzer': 'grafl', 'benchmark': 'hermes', 'fuzz_target': 'parse', 'rep': 0,
               'snapshot': 1, 'mutator': 'wrap', 'count': 2, 'entries': 2, 'cov_entries': 1}
        crash_only = {**row, 'mutator': 'pump', 'count': 0, 'entries': 0, 'crashes': 1}
        payload = {'targets': [{'fuzzers': [{'extra_sections': [{'charts': [
            {'id': 'mutator-interval-data', 'rows': [row, crash_only]},
        ]}]}]}]}
        with tempfile.TemporaryDirectory() as tmp, patch('fuzzmeter.reporting.static_report.build_payload', return_value=payload), patch('fuzzmeter.reporting.static_report.write_assets'):
            root = Path(tmp)
            report = write_report(root, out_dir=root / 'report')
            with (report / 'mutators.csv').open(newline='', encoding='utf-8') as handle:
                parsed = list(csv.DictReader(handle))
            with (report / 'mutator_metrics.csv').open(newline='', encoding='utf-8') as handle:
                extended = list(csv.DictReader(handle))
        self.assertEqual(['fuzzer', 'benchmark', 'fuzz_target', 'rep', 'snapshot', 'mutator', 'count'], list(parsed[0]))
        self.assertEqual('2', parsed[0]['count'])
        self.assertEqual(1, len(parsed))
        self.assertEqual('1', extended[0]['cov_entries'])
        self.assertEqual(2, len(extended))
        self.assertEqual([
            'fuzzer', 'benchmark', 'fuzz_target', 'rep', 'snapshot', 'elapsed_s', 'mutator',
            'entries', 'cov_entries', 'crashes', 'hangs', 'emitted', 'discarded',
            'new_entries_grafl', 'cov_entries_grafl', 'total_execs',
            'cov_rate', 'exec_share', 'yield', 'discard_rate',
        ], list(extended[0]))
        # Values the row lacks are empty fields, not '-' or 'None'.
        self.assertEqual({''}, {extended[0]['emitted'], extended[0]['yield'], extended[1]['discarded']})

    def test_first_reproduced_afl_crash_is_linked_to_deduplicated_bug(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            db_path = root / 'fuzzmeter.db'
            seeded_run_db(db_path)
            trial = SimpleNamespace(db_id=1, start_ts=0, config=SimpleNamespace(
                case=SimpleNamespace(fuzzer=SimpleNamespace(id='grafl', name='afl_grammarinator')),
                fuzz_target=SimpleNamespace(benchmark=SimpleNamespace(name='hermes'), fuzz_target='parse'),
            ))
            metadata = {'issue_type': 'crash', 'top_func': 'parse', 'frames': ['parse'], 'output': ''}
            with DB.open(db_path) as db:
                save_crash_hits(db=db, run_id='run', trial=trial, snapshot_id=7, reproduced=[
                    ('crash|parse', {**metadata, 'afl_crash_file': 'id:000007,sig:06,time:2000,execs:10,wrap'}, 20),
                    ('crash|parse', {**metadata, 'afl_crash_file': 'id:000008,sig:06,time:1000,execs:11,wrap'}, 10),
                ])
                db.exec(
                    "INSERT INTO trials(trial_id, run_id, fuzzer, benchmark, fuzz_target, rep, status, started_ts) "
                    "VALUES(2, 'run', 'fuzzer', 'bench', 'target', 1, 'running', 1)"
                )
                save_crash_hits(db=db, run_id='run', trial=SimpleNamespace(**{**vars(trial), 'db_id': 2}), snapshot_id=9, reproduced=[
                    ('crash|parse', {**metadata, 'afl_crash_file': 'id:000001,sig:06,time:5000,execs:3,pump'}, 50),
                ])
                origin = db.q1('SELECT bug_id,source_name FROM grafl_bug_origins WHERE trial_id=1')
                origins = [(row['trial_id'], row['source_name']) for row in db.q('SELECT trial_id, source_name FROM grafl_bug_origins ORDER BY trial_id')]
            context = replace(_context(), run_dir=root, bugs=[{'bug_id': origin['bug_id']}, {'bug_id': origin['bug_id'] + 1, 'first_seen_elapsed_seconds': 90}])
            sections = build_extra_sections(context)
            charts = {chart.id: chart for chart in sections[0].charts}
            payload = next(chart for chart in serialize_extra_sections(sections)[0]['charts'] if chart['id'] == 'unique-bug-timeline')

        self.assertIn('time:1000', origin['source_name'])
        timeline = charts['unique-bug-timeline']
        self.assertEqual(['Bug 2 (no AFL crash file)', 'Bug 1'], payload['y_labels'])
        self.assertEqual('Rep 0', payload['series'][0]['points'][0]['label'])
        # Bug 2 has no AFL crash file; it is the last row, drawn at the bottom (y = 0).
        self.assertEqual(['Bug 2 (no AFL crash file)', 'Bug 1'], timeline.y_labels)
        points = {series.id: [(point.x, point.y, point.label) for point in series.points] for series in timeline.series}
        self.assertEqual({'wrap': [(1.0, 1, 'Rep 0')], 'pump': [(5.0, 1, 'Rep 1')], 'no-afl-crash-file': [(90, 0, None)]}, points)
        rows = charts['unique-bug-data'].rows
        self.assertEqual([(1, 0, 'wrap'), (1, 1, 'pump'), (2, None, 'no AFL crash file')], [(row['bug_id'], row['rep'], row['mutator']) for row in rows])
        self.assertIn('rep', [column.key for column in charts['unique-bug-data'].columns])
        # Each repetition keeps its own earliest AFL crash file for the bug.
        self.assertEqual([(1, 'id:000008,sig:06,time:1000,execs:11,wrap'), (2, 'id:000001,sig:06,time:5000,execs:3,pump')], origins)
        self.assertEqual(1, charts['unique-bug-timeline'].series[0].points[0].x)
        self.assertEqual(1, charts['unique-bugs-by-mutator'].series[0].values[0])
        self.assertIn('1 of 2', charts['unique-bug-data'].subtitle)
        self.assertIn('1 of 2 unique bugs have no AFL crash-file attribution', charts['notes'].rows[0]['note'])


if __name__ == '__main__':
    unittest.main()
