'''Render GRAFL mutator efficiency, coverage, and failure charts.'''

from __future__ import annotations

from collections import defaultdict
from dataclasses import replace
from typing import Any, Callable

from fuzzers.afl_grammarinator.run.analysis import collect_rows, summarize
from fuzzers.afl_grammarinator.run.metrics import parse_afl_name
from fuzzmeter.db.base import open_readonly_connection
from fuzzmeter.reporting.plugin_api import (
    ChartSeries,
    ChartSpec,
    DataPoint,
    ExtraSection,
    ReportingContext,
    TableColumn,
)

# One hue per mutator family, lighter or darker within it; both ends stay readable on light and dark surfaces.
MUTATOR_COLORS = {
    'generate': '#6b7280',
    # regenerate (orange)
    'regenerate_rule': '#ab672b',
    'regenerate_rare': '#daa06c',
    # replicate and pump (purple)
    'replicate_quantified': '#7029a3',
    'replicate_with_variation': '#9543d0',
    'pump_recursion': '#b67cde',
    # pool (green)
    'replace_from_pool': '#279b61',
    'insert_quantified_from_pool': '#30c078',
    'replace_quantifier_from_pool': '#50d391',
    'wrap_from_pool': '#78ddab',
    # local (blue)
    'swap_local_nodes': '#275d9b',
    'copy_local_node': '#2c69af',
    'insert_local_node': '#3176c4',
    'shuffle_quantifieds': '#3f82cf',
    'merge_names': '#5490d4',
    'switch_alternative_keep_children': '#649ad8',
    'hoist_rule': '#74a5dc',
    'delete_quantified': '#85afe0',
    # unrestricted (red)
    'unrestricted_delete': '#ab2b36',
    'unrestricted_hoist_rule': '#da6c75',
}
NEUTRAL_COLOR = '#8a8f98'
NO_CRASH_FILE_COLOR = '#8a8f98'

# Fewest emitted inputs per window and repetition for which a ratio chart still plots a point.
MIN_EMITTED = 50
# Chart types that get a whole row of the report grid to themselves.
WIDE_CHART_TYPES = ('bar', 'hbar', 'heatmap', 'table')


def _color(name: str) -> str:
    '''Keep a mutator's color stable across charts and report runs.'''
    return MUTATOR_COLORS.get(name, NEUTRAL_COLOR)


def _series(
    rows: list[dict[str, Any]], names: list[str], key: str, *,
    den: Callable[[dict[str, Any]], float | None] | None = None,
    cumulative: bool = False, scale: float = 1, min_den: float = 0,
) -> list[ChartSeries]:
    '''Summarize one window metric by median and IQR across repetitions at each elapsed time.

    With ``den`` the line is the pooled ratio sum(key) / sum(den) over the repetitions and the band is the IQR of the
    per-repetition ratios. Windows and repetitions whose denominator is below ``min_den`` are left out.
    '''
    by_rep: dict[int, dict[int, dict[str, dict[str, Any]]]] = defaultdict(lambda: defaultdict(dict))
    for row in rows:
        by_rep[row['rep']][row['elapsed_s']][row['mutator']] = row
    all_times = sorted({elapsed for windows in by_rep.values() for elapsed in windows})
    out = []
    for name in names:
        values: dict[int, list[float]] = defaultdict(list)
        parts: dict[int, list[tuple[float, float]]] = defaultdict(list)
        for windows in by_rep.values():
            running = 0.0
            for elapsed in sorted(windows):
                row = windows[elapsed].get(name)
                value = None if row is None else row.get(key)
                if cumulative:
                    if row is not None and value is None:
                        continue
                    running += float(value or 0)
                    values[elapsed].append(running)
                elif den:
                    denominator = None if row is None else den(row)
                    if value is not None and denominator is not None:
                        parts[elapsed].append((float(value), float(denominator)))
                elif value is not None:
                    values[elapsed].append(float(value) * scale)
        points = []
        for elapsed in all_times:
            if parts[elapsed]:
                pooled = sum(denominator for _, denominator in parts[elapsed])
                reps = [scale * value / denominator for value, denominator in parts[elapsed] if denominator >= max(min_den, 1e-9)]
                if pooled >= max(min_den, 1e-9):
                    y = scale * sum(value for value, _ in parts[elapsed]) / pooled
                    lo, hi = summarize(reps)[1:] if reps else (y, y)
                    points.append(DataPoint(x=elapsed, y=y, lo=lo, hi=hi))
            elif values[elapsed]:
                mid, lo, hi = summarize(values[elapsed])
                points.append(DataPoint(x=elapsed, y=mid, lo=lo, hi=hi))
        if points:
            out.append(ChartSeries(id=name, label=name, points=points, color_hint=_color(name)))
    return out


def _exec_rows(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    '''Collapse the mutator rows into one 'all' row per repetition and window with GRAFL output and execution rates.'''
    windows: dict[tuple[int, int], dict[str, Any]] = {}
    for row in rows:
        window = windows.setdefault((row['rep'], row['elapsed_s']), {
            'rep': row['rep'], 'elapsed_s': row['elapsed_s'], 'mutator': 'all', 'emitted': None, 'total_execs': row['total_execs'],
        })
        if row['emitted'] is not None:
            window['emitted'] = (window['emitted'] or 0) + row['emitted']
    previous: dict[int, int] = {}
    for rep, elapsed in sorted(windows):
        window = windows[rep, elapsed]
        length = elapsed - previous.get(rep, 0)
        previous[rep] = elapsed
        executions = window['total_execs']
        window['exec_per_s'] = None if executions is None or length <= 0 else executions / length
    return list(windows.values())


def _totals(rows: list[dict[str, Any]], key: str) -> dict[str, float]:
    '''Sum one row field per mutator over all repetitions and windows.'''
    totals: dict[str, float] = defaultdict(float)
    for row in rows:
        totals[row['mutator']] += row[key] or 0
    return totals


def _share_yield(rows: list[dict[str, Any]], names: list[str], min_emitted: int) -> list[ChartSeries]:
    '''Place each mutator by its execution share and +cov yield over the full run of every repetition.'''
    emitted: dict[tuple[str, int], float] = defaultdict(float)
    cov: dict[tuple[str, int], float] = defaultdict(float)
    total: dict[int, float] = defaultdict(float)
    for row in rows:
        if row['emitted'] is not None:
            emitted[row['mutator'], row['rep']] += row['emitted']
            cov[row['mutator'], row['rep']] += row['cov_entries'] or 0
            total[row['rep']] += row['emitted']
    series = []
    for name in names:
        shares = [100 * count / total[rep] for (mutator, rep), count in emitted.items() if mutator == name and total[rep]]
        yields = [1000 * cov[name, rep] / count for (mutator, rep), count in emitted.items() if mutator == name and count >= max(min_emitted, 1)]
        if shares and yields:
            (share, share_lo, share_hi), (yield_, yield_lo, yield_hi) = summarize(shares), summarize(yields)
            series.append(ChartSeries(
                id=name, label=name, color_hint=_color(name),
                points=[DataPoint(x=share, y=yield_, lo=yield_lo, hi=yield_hi, x_lo=share_lo, x_hi=share_hi)],
            ))
    return series


def _discard_rates(rows: list[dict[str, Any]], names: list[str]) -> list[ChartSeries]:
    '''Summarize each mutator's discarded share of attempted inputs over the full run of every repetition.'''
    counts: dict[tuple[str, int], list[float]] = defaultdict(lambda: [0, 0])
    for row in rows:
        if row['emitted'] is not None and row['discarded'] is not None:
            counts[row['mutator'], row['rep']][0] += row['discarded']
            counts[row['mutator'], row['rep']][1] += row['emitted'] + row['discarded']
    series = []
    for name in names:
        rates = [100 * discarded / attempted for (mutator, _), (discarded, attempted) in counts.items() if mutator == name and attempted]
        if rates:
            median_rate, low, high = summarize(rates)
            series.append(ChartSeries(
                id=name, label=name, color_hint=_color(name), values=[median_rate],
                points=[DataPoint(x=0, y=median_rate, lo=low, hi=high)],
            ))
    return sorted(series, key=lambda entry: (-entry.values[0], entry.id))


def _time_costs(rows: list[dict[str, Any]], names: list[str]) -> list[dict[str, Any]]:
    '''Pool each mutator's generation and AFL++ time over all repetitions and windows that report both.'''
    sums: dict[str, dict[str, float]] = defaultdict(lambda: defaultdict(float))
    for row in rows:
        if row['grafl_ms'] is not None:
            for key in ('time_ms', 'exec_ms', 'grafl_ms', 'emitted', 'cov_entries'):
                sums[row['mutator']][key] += row[key] or 0
    return [
        {
            'mutator': name,
            'time_per_emitted': sums[name]['time_ms'] / sums[name]['emitted'] if sums[name]['emitted'] else None,
            'exec_per_emitted': sums[name]['exec_ms'] / sums[name]['emitted'] if sums[name]['emitted'] else None,
            'time_share': 100 * sums[name]['time_ms'] / sums[name]['grafl_ms'] if sums[name]['grafl_ms'] else None,
            'cov_per_s': 1000 * sums[name]['cov_entries'] / sums[name]['grafl_ms'] if sums[name]['grafl_ms'] else None,
        }
        for name in names if name in sums
    ]


def _heatmap(rows: list[dict[str, Any]], names: list[str], key: str, den_key: str | None = None) -> tuple[list[ChartSeries], list[dict[str, float]]]:
    '''Pool each mutator's ``key`` over the repetitions into one cell per elapsed-time window.

    A cell is the percentage of ``den_key`` of the same mutator, or of ``key`` of all mutators without one; its label
    holds the counts behind it. The second result gives the denominator of each window across mutators.
    '''
    counts: dict[tuple[str, int], float] = defaultdict(float)
    basis: dict[tuple[str, int], float] = defaultdict(float)
    window: dict[int, float] = defaultdict(float)
    for row in rows:
        if row.get(key) is not None:
            counts[row['mutator'], row['elapsed_s']] += row[key]
            basis[row['mutator'], row['elapsed_s']] += row[den_key] if den_key else row[key]
            window[row['elapsed_s']] += row[den_key] if den_key else row[key]
    series = []
    for name in names:
        points = [
            DataPoint(
                x=elapsed, y=100 * count / (basis[mutator, elapsed] if den_key else window[elapsed]),
                label=f'{count:.0f} of {basis[mutator, elapsed] if den_key else window[elapsed]:.0f}',
            )
            for (mutator, elapsed), count in sorted(counts.items(), key=lambda item: item[0][1])
            if mutator == name and (basis[mutator, elapsed] if den_key else window[elapsed])
        ]
        if points:
            series.append(ChartSeries(id=name, label=name, points=points, color_hint=_color(name)))
    return series, [{'x': elapsed, 'total': total} for elapsed, total in sorted(window.items())]


def _bars(counts: dict[str, float], names: list[str]) -> list[ChartSeries]:
    '''Make one bar per mutator, the largest first.'''
    return [
        ChartSeries(id=name, label=name, values=[counts.get(name, 0)], color_hint=_color(name))
        for name in sorted(names, key=lambda name: (-counts.get(name, 0), name))
    ]


def _share_area(rows: list[dict[str, Any]], names: list[str], key: str, *, min_total: float = 0) -> list[ChartSeries]:
    '''Turn per-window volume into a 100 percent stacked area; windows without data or below ``min_total`` are left out.'''
    windows: dict[int, dict[str, float]] = defaultdict(lambda: defaultdict(float))
    for row in rows:
        if row.get(key) is not None:
            windows[row['elapsed_s']][row['mutator']] += float(row[key])
    windows = {elapsed: counts for elapsed, counts in windows.items() if sum(counts.values()) >= max(min_total, 1e-9)}
    return [
        ChartSeries(
            id=name,
            label=name,
            color_hint=_color(name),
            points=[
                DataPoint(x=elapsed, y=100 * counts.get(name, 0) / sum(counts.values()))
                for elapsed, counts in sorted(windows.items())
            ],
        )
        for name in names
    ]


def _bug_origins(ctx: ReportingContext) -> list[dict[str, Any]]:
    '''Read GRAFL's recorded first AFL crash file of each known deduplicated bug and repetition.'''
    path = ctx.run_dir / 'fuzzmeter.db'
    if not path.is_file() or not ctx.bugs:
        return []
    with open_readonly_connection(path) as db:
        columns = {row['name'] for row in db.execute('PRAGMA table_info(grafl_bug_origins)')}
        if not columns:
            return []
        reps = {int(trial.trial_id): trial.rep for trial in ctx.trials}
        bug_ids = {int(bug['bug_id']) for bug in ctx.bugs}
        # Runs measured before origins were recorded per repetition only know the earliest crash of each bug.
        trial_column = 'trial_id' if 'trial_id' in columns else 'NULL'
        origins = []
        for row in db.execute(f'SELECT bug_id, {trial_column} AS trial_id, source_name FROM grafl_bug_origins'):
            parsed = parse_afl_name(row['source_name'])
            if int(row['bug_id']) in bug_ids and parsed is not None:
                origins.append({
                    'bug_id': int(row['bug_id']), 'rep': reps.get(row['trial_id']),
                    'elapsed_s': parsed[2] / 1000, 'mutator': parsed[0],
                })
    return sorted(origins, key=lambda origin: (origin['bug_id'], origin['elapsed_s']))


def build_extra_sections(ctx: ReportingContext, min_emitted: int = MIN_EMITTED) -> list[ExtraSection]:
    '''Build GRAFL-only charts using the existing report plugin API.

    Ratio charts skip windows with fewer than ``min_emitted`` emitted inputs.
    '''
    rows, warnings = collect_rows(ctx)
    if not rows:
        return []
    cov_totals = _totals(rows, 'cov_entries')
    entry_totals = _totals(rows, 'entries')
    names = sorted(entry_totals, key=lambda name: (-cov_totals[name], -entry_totals[name], name))
    origins = _bug_origins(ctx)
    earliest = {origin['bug_id']: origin for origin in sorted(origins, key=lambda origin: -origin['elapsed_s'])}
    unattributed = sorted((bug for bug in ctx.bugs if int(bug['bug_id']) not in earliest), key=lambda bug: int(bug['bug_id']))
    missing_origins = len(unattributed)
    for origin in origins:
        if origin['mutator'] not in names:
            names.append(origin['mutator'])
    names.sort(key=lambda name: (-cov_totals[name], -entry_totals[name], name))
    stats_available = any(row['emitted'] is not None for row in rows)
    cov_available = any(row['cov_entries'] is not None for row in rows)
    charts = []
    exec_rows = _exec_rows(rows)
    if any(row['total_execs'] is not None for row in exec_rows):
        charts.extend([
            ChartSpec(
                id='exec-rate', type='line', title='Executions per second',
                subtitle='Window delta of total executions over window length; median and IQR across repetitions.',
                x_mode='time', y_title='exec/s', series=_series(exec_rows, ['all'], 'exec_per_s'),
            ),
            ChartSpec(
                id='output-share', type='line', title='GRAFL output share of all executions',
                subtitle='Pooled emitted / total executions per window; median and IQR across repetitions.',
                x_mode='time', y_title='Share of executions (%)',
                series=_series(exec_rows, ['all'], 'emitted', den=lambda row: row['total_execs'], scale=100, min_den=min_emitted),
            ),
        ])
    if cov_available:
        charts.append(ChartSpec(
            id='cumulative-cov', type='line', title='Cumulative +cov entries by mutator',
            subtitle='Median and IQR across repetitions; logarithmic elapsed time.',
            x_mode='time', x_scale='log', series=_series(rows, names, 'cov_entries', cumulative=True),
        ))
        series, totals = _heatmap(rows, names, 'cov_entries', 'entries')
        charts.append(ChartSpec(
            id='cov-rate', type='heatmap', title='+cov share of each mutator\'s new queue entries',
            subtitle='Pooled over repetitions; hover a cell for the counts.', x_mode='time',
            x_title='Elapsed time', y_title='New queue entries per window', series=series, rows=totals,
        ))
    if stats_available and cov_available:
        charts.extend([
            ChartSpec(
                id='yield', type='line', title='+cov yield per 1,000 emitted inputs',
                subtitle='Snapshot windows; median and IQR across repetitions.',
                x_mode='time', y_scale_switch=True,
                series=_series(rows, names, 'cov_entries', den=lambda row: row['emitted'], scale=1000, min_den=min_emitted),
            ),
            ChartSpec(
                id='exec-share', type='stacked_area', title='Share of emitted inputs',
                subtitle='Execution volume by mutator in each snapshot window.',
                x_mode='time', y_mode='percent', series=_share_area(rows, names, 'emitted', min_total=min_emitted),
            ),
            ChartSpec(
                id='discard-rate', type='hbar', title='Discarded input share by mutator',
                subtitle='Discarded / (emitted + discarded) over the full run; median and IQR across repetitions.',
                x_title='Discarded share of attempted inputs (%)', series=_discard_rates(rows, names),
            ),
        ])
    if any(row['grafl_ms'] is not None for row in rows):
        window_ms: dict[tuple[int, int], float] = defaultdict(float)
        for row in rows:
            window_ms[row['rep'], row['elapsed_s']] += row['grafl_ms'] or 0
        charts.append(ChartSpec(
            id='time-share', type='line', title='Share of GRAFL time',
            subtitle='Mutator time_ms + exec_ms over that of all mutators per window; median and IQR across repetitions.',
            x_mode='time', y_title='Share of GRAFL time (%)',
            series=_series(rows, names, 'grafl_ms', den=lambda row: window_ms[row['rep'], row['elapsed_s']], scale=100),
        ))
        if cov_available:
            charts.append(ChartSpec(
                id='cov-per-s', type='line', title='+cov entries per second of GRAFL time',
                subtitle=(
                    'cov_entries / (time_ms + exec_ms) per window; median and IQR across repetitions; '
                    f'a repetition counts in a window once the mutator emitted at least {min_emitted} inputs.'
                ),
                x_mode='time', y_title='+cov/s', y_scale_switch=True,
                series=_series(
                    rows, names, 'cov_entries', scale=1000,
                    den=lambda row: row['grafl_ms'] if (row['emitted'] or 0) >= min_emitted else None,
                ),
            ))
        charts.append(ChartSpec(
            id='time-costs', type='table', title='GRAFL time per mutator',
            subtitle='Pooled over all repetitions and windows; time_ms includes failed generation attempts.',
            columns=[
                TableColumn(key='mutator', label='Mutator'),
                TableColumn(key='time_per_emitted', label='time_ms / emitted (ms)', kind='float'),
                TableColumn(key='exec_per_emitted', label='exec_ms / emitted (ms)', kind='float'),
                TableColumn(key='time_share', label='time_ms / (time_ms + exec_ms)', kind='pct'),
                TableColumn(key='cov_per_s', label='+cov/s', kind='float'),
            ],
            rows=_time_costs(rows, names),
        ))
    charts.extend([
        ChartSpec(
            id='raw-crashes', type='hbar', title='AFL crashes by mutator',
            subtitle=f'Raw AFL crash files, total over {len(ctx.trials)} repetitions; not deduplicated.',
            series=_bars(_totals(rows, 'crashes'), names),
        ),
        ChartSpec(
            id='hangs', type='hbar', title='AFL hangs by mutator',
            subtitle=f'Raw AFL hang files, total over {len(ctx.trials)} repetitions.',
            series=_bars(_totals(rows, 'hangs'), names),
        ),
    ])
    if ctx.bugs:
        # Rows run from the earliest attributed bug down to the bugs without an AFL crash file.
        bug_ids = [origin['bug_id'] for origin in sorted(earliest.values(), key=lambda origin: (origin['elapsed_s'], origin['bug_id']))]
        bug_ids += [int(bug['bug_id']) for bug in unattributed]
        row_of = {bug_id: len(bug_ids) - 1 - index for index, bug_id in enumerate(bug_ids)}
        row_labels = [f'Bug {bug_id}' if bug_id in earliest else f'Bug {bug_id} (no AFL crash file)' for bug_id in bug_ids]
        timeline = [
            ChartSeries(
                id=name, label=name, color_hint=_color(name),
                points=[
                    DataPoint(x=origin['elapsed_s'], y=row_of[origin['bug_id']], label=None if origin['rep'] is None else f"Rep {origin['rep']}")
                    for origin in origins if origin['mutator'] == name
                ],
            ) for name in names
        ]
        if unattributed:
            timeline.append(ChartSeries(
                id='no-afl-crash-file', label='no AFL crash file (first found by replay)', color_hint=NO_CRASH_FILE_COLOR,
                points=[
                    DataPoint(x=bug['first_seen_elapsed_seconds'], y=row_of[int(bug['bug_id'])])
                    for bug in unattributed if bug.get('first_seen_elapsed_seconds') is not None
                ],
            ))
        attribution = f'{len(earliest)} of {len(ctx.bugs)} unique bugs have a recorded AFL crash file'
        charts.extend([
            ChartSpec(
                id='unique-bug-timeline', type='scatter', title='First AFL crash for each unique bug',
                subtitle=f'One point per repetition at the time of its first recorded AFL crash; color identifies the mutator. {attribution}.',
                x_mode='time', y_labels=row_labels[::-1], series=[series for series in timeline if series.points],
            ),
            ChartSpec(
                id='unique-bugs-by-mutator', type='hbar', title='Unique bugs by first AFL crash mutator',
                subtitle=f'Unique bugs counted once over all repetitions, by the mutator of their earliest AFL crash. {attribution}.',
                series=_bars({name: sum(origin['mutator'] == name for origin in earliest.values()) for name in names}, names),
            ),
            ChartSpec(
                id='unique-bug-data', type='table', title='Unique bug first-crash attribution',
                subtitle=f'{attribution}; bugs without one are listed as well.',
                columns=[
                    TableColumn(key='bug_id', label='Bug ID'), TableColumn(key='rep', label='rep'),
                    TableColumn(key='elapsed_s', label='First crash (s)'), TableColumn(key='mutator', label='Mutator'),
                ],
                rows=[
                    *origins,
                    *({'bug_id': int(bug['bug_id']), 'rep': None, 'elapsed_s': None, 'mutator': 'no AFL crash file'} for bug in unattributed),
                ],
            ),
        ])
    if stats_available and cov_available:
        charts.append(ChartSpec(
            id='share-yield', type='scatter', title='Execution share vs +cov yield',
            subtitle=(
                'Median and IQR bars across repetitions, one point per mutator over the full run; '
                f'yield needs at least {min_emitted} emitted inputs in a repetition.'
            ),
            x_title='Execution share of emitted inputs (%)', y_title='+cov entries per 1,000 emitted inputs',
            series=_share_yield(rows, names, min_emitted),
        ))
    basis = 'cov_entries' if cov_available else 'entries'
    for chart_id, title, subtitle, key in (
        ('mutator-usefulness-ratio', 'Mutator share of new entries', f'Based on {"+cov" if cov_available else "all"} entries; pooled over repetitions.', basis),
        ('all-entry-share', 'Share of all new queue entries', 'Includes hit-count bucket discoveries; pooled over repetitions.', 'entries'),
    ):
        series, totals = _heatmap(rows, names, key)
        charts.append(ChartSpec(
            id=chart_id, type='heatmap', title=title, subtitle=subtitle, x_mode='time',
            x_title='Elapsed time', y_title='New entries per window', series=series, rows=totals,
        ))
    charts.extend([
        ChartSpec(
            id='event-volume', type='line', title='New queue entry volume',
            subtitle='Absolute entries per snapshot window; +cov and all entries.',
            x_mode='time', series=[
                ChartSeries(id=key, label=key, points=[DataPoint(x=elapsed, y=volume) for elapsed, volume in points], color_hint=color)
                for key, color, points in (
                    ('+cov', '#2ca02c', _volume(rows, 'cov_entries')),
                    ('all entries', '#1f77b4', _volume(rows, 'entries')),
                ) if points
            ],
        ),
    ])
    if warnings or not stats_available or missing_origins:
        notes = [*warnings]
        if not stats_available:
            notes.append('grafl_stats.csv is unavailable; execution-share, yield, and discard metrics have no denominator.')
        if missing_origins:
            notes.append(f'{missing_origins} of {len(ctx.bugs)} unique bugs have no AFL crash-file attribution; they may have been found by sanitized corpus replay.')
        charts.append(ChartSpec(
            id='notes', type='table', title='Mutator measurement notes',
            columns=[TableColumn(key='note', label='Note')], rows=[{'note': note} for note in notes],
        ))
    charts.append(ChartSpec(
        id='mutator-interval-data', type='table', title='Per-snapshot mutator data',
        subtitle='Raw interval counts and derived rates; also exported as mutator_metrics.csv.',
        columns=[TableColumn(key=key, label=key, kind='float' if key in ('cov_rate', 'exec_share', 'yield', 'discard_rate') else 'text') for key in (
            'fuzzer', 'benchmark', 'fuzz_target', 'rep', 'snapshot', 'elapsed_s', 'mutator',
            'entries', 'cov_entries', 'crashes', 'hangs', 'emitted', 'discarded',
            'new_entries_grafl', 'cov_entries_grafl', 'total_execs',
            'cov_rate', 'exec_share', 'yield', 'discard_rate',
        )],
        rows=rows, collapsed=True,
    ))
    return [ExtraSection(id='grafl-mutators', title='GRAFL mutators', charts=[replace(chart, wide=chart.type in WIDE_CHART_TYPES) for chart in charts])]


def _volume(rows: list[dict[str, Any]], key: str) -> list[tuple[int, float]]:
    '''Median across repetitions of the entries all mutators added in each elapsed-time window.'''
    volumes: dict[int, dict[int, int]] = defaultdict(lambda: defaultdict(int))
    for row in rows:
        if row.get(key) is not None:
            volumes[row['elapsed_s']][row['rep']] += row[key]
    return [(elapsed, summarize(list(per_rep.values()))[0]) for elapsed, per_rep in sorted(volumes.items())]


def build_debug_info(ctx: ReportingContext) -> dict[str, Any]:
    '''Expose collection and reconciliation diagnostics in report debug data.'''
    rows, warnings = collect_rows(ctx)
    return {'mutator_rows': len(rows), 'grafl_warnings': warnings}
