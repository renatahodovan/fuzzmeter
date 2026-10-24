'''Derive per-snapshot GRAFL rates and repetition summaries for reports.'''

from __future__ import annotations

from collections import defaultdict
from statistics import median
from typing import Any

from fuzzmeter.reporting.plugin_api import ReportingContext

_COUNTERS = ('emitted', 'discarded', 'new_entries', 'cov_entries')
# Cumulative milliseconds that older GRAFL builds do not report; their deltas stay None instead of 0.
_TIMES = ('time_ms', 'exec_ms')


def collect_rows(ctx: ReportingContext) -> tuple[list[dict[str, Any]], list[str]]:
    '''Combine each repetition's interval events with cumulative process counters.'''
    rows: list[dict[str, Any]] = []
    warnings: list[str] = []
    for trial in ctx.trials:
        old_stats: dict[str, dict[str, int]] = {}
        old_events: dict[str, dict[str, int]] = {}
        old_hangs: dict[str, int] = {}
        old_execs = 0
        queue_by_instance: dict[str, int] = defaultdict(int)
        latest_stats_by_instance: dict[str, dict[str, int]] = {}
        for point in ctx.timeseries(trial.trial_id).get('points') or []:
            metric = (point.get('stats') or {}).get('custom_metrics') or {}
            if not isinstance(metric, dict):
                continue
            events = metric.get('events') or {}
            raw_events = metric.get('raw_events_total') or {}
            if raw_events:
                events = {
                    name: {
                        field: max(0, int(values.get(field, 0)) - int(old_events.get(name, {}).get(field, 0)))
                        for field in ('entries', 'cov_entries', 'crashes')
                    }
                    for name, values in raw_events.items()
                }
                old_events = raw_events
            if not events and isinstance(metric.get('counts'), dict):
                events = {name: {'entries': count} for name, count in metric['counts'].items()}
            hangs = metric.get('hangs_total') or {}
            stats = metric.get('grafl_stats')
            elapsed = int(point.get('elapsed_s') or 0)
            snapshot = int(point.get('idx') or 0)
            execs = metric.get('total_execs')
            exec_delta = None if execs is None else max(0, int(execs) - old_execs)
            if execs is not None:
                old_execs = int(execs)
            names = set(events) | set(hangs) | set(old_hangs)
            if isinstance(stats, dict):
                names.update(stats)
                names.update(old_stats)
            frame: list[dict[str, Any]] = []
            for name in sorted(names):
                event = events.get(name) or {}
                current = stats.get(name, {}) if isinstance(stats, dict) else {}
                previous = old_stats.get(name, {})
                deltas = {
                    field: max(0, int(current.get(field, 0)) - int(previous.get(field, 0)))
                    for field in _COUNTERS
                } if isinstance(stats, dict) else {}
                times = {
                    field: None if current.get(field) is None else max(0, int(current[field]) - int(previous.get(field) or 0))
                    for field in _TIMES
                }
                entries = int(event.get('entries') or 0)
                cov = event.get('cov_entries')
                emitted = deltas.get('emitted')
                discarded = deltas.get('discarded')
                frame.append({
                    'fuzzer': ctx.fuzzer,
                    'benchmark': ctx.benchmark,
                    'fuzz_target': ctx.fuzz_target,
                    'rep': trial.rep,
                    'trial_id': trial.trial_id,
                    'snapshot': snapshot,
                    'elapsed_s': elapsed,
                    'mutator': name,
                    'count': entries,
                    'entries': entries,
                    'cov_entries': None if cov is None else int(cov),
                    'crashes': int(event.get('crashes') or 0),
                    'hangs': max(0, int(hangs.get(name, 0)) - old_hangs.get(name, 0)),
                    'emitted': emitted,
                    'discarded': discarded,
                    'new_entries_grafl': deltas.get('new_entries'),
                    'cov_entries_grafl': deltas.get('cov_entries'),
                    'total_execs': exec_delta,
                    'time_ms': times['time_ms'],
                    'exec_ms': times['exec_ms'],
                    'grafl_ms': None if times['time_ms'] is None or times['exec_ms'] is None
                    else times['time_ms'] + times['exec_ms'],
                    'cov_rate': None if cov is None or entries == 0 else int(cov) / entries,
                    'discard_rate': None if emitted is None or discarded is None or emitted + discarded == 0
                    else discarded / (emitted + discarded),
                    'yield': None if emitted is None or emitted == 0 or cov is None
                    else 1000 * int(cov) / emitted,
                })
            total_emitted = sum(row['emitted'] or 0 for row in frame)
            for row in frame:
                row['exec_share'] = (
                    None if row['emitted'] is None or total_emitted == 0
                    else row['emitted'] / total_emitted
                )
            rows.extend(frame)
            if isinstance(stats, dict):
                old_stats = stats
            old_hangs = hangs
            if metric.get('raw_queue_by_instance_total'):
                queue_by_instance = metric['raw_queue_by_instance_total']
            else:
                for instance, count in (metric.get('queue_by_instance') or {}).items():
                    queue_by_instance[instance] += int(count)
            if metric.get('stats_by_instance'):
                latest_stats_by_instance = metric['stats_by_instance']
        for instance, counters in latest_stats_by_instance.items():
            counted = sum(int(value) for value in counters.values())
            observed = queue_by_instance.get(instance, 0)
            if counted != observed:
                warnings.append(
                    f'Rep {trial.rep}, {instance}: GRAFL reported {counted} queue entries; '
                    f'AFL filenames showed {observed}. The custom mutator may not recognize every entry.'
                )
    return rows, warnings


def summarize(values: list[float]) -> tuple[float, float, float]:
    '''Return median and linearly interpolated 25th and 75th percentiles.'''
    ordered = sorted(values)
    if not ordered:
        raise ValueError('Cannot summarize empty values')
    quartiles = []
    for fraction in (0.25, 0.75):
        position = (len(ordered) - 1) * fraction
        lower = int(position)
        upper = min(lower + 1, len(ordered) - 1)
        quartiles.append(ordered[lower] + (ordered[upper] - ordered[lower]) * (position - lower))
    return float(median(ordered)), quartiles[0], quartiles[1]
