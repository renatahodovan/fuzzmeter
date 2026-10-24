'''Collect GRAFL AFL++ filename events and per-mutator execution counters.'''

from __future__ import annotations

import csv

from collections import defaultdict
from pathlib import Path
from typing import Any

_FIELDS = ('emitted', 'discarded', 'new_entries', 'cov_entries', 'time_ms', 'exec_ms')
# Columns that older GRAFL builds do not write; their values stay None instead of 0.
_OPTIONAL_FIELDS = ('time_ms', 'exec_ms')


def parse_afl_name(name: str) -> tuple[str, bool, int] | None:
    '''Read AFL's comma-separated metadata without assuming an op: prefix.'''
    fields = name.split(',')
    if not fields or not fields[0].startswith('id:'):
        return None
    if any(field.startswith(('sync:', 'orig:')) for field in fields):
        return None
    time_ms = None
    mutator = None
    cov = False
    for field in fields[1:]:
        if field == '+cov':
            cov = True
        elif field.startswith('time:'):
            try:
                time_ms = int(field[5:])
            except ValueError:
                return None
        elif field.startswith('op:'):
            mutator = field
        elif ':' not in field:
            mutator = field
    if not mutator or time_ms is None or time_ms < 0:
        return None
    return mutator, cov, time_ms


def _read_stats(trial_root: Path, cutoff_ms: int | None) -> tuple[dict[str, dict[str, int | None]], int | None, dict[str, dict[str, int]]]:
    '''Take the latest complete counter state per instance at or before the cutoff.

    A counter missing from any instance's CSV is None in the totals of the mutators that instance reports.
    '''
    totals: dict[str, dict[str, int | None]] = defaultdict(lambda: defaultdict(int))
    by_instance: dict[str, dict[str, int]] = {}
    total_execs = 0
    found = False
    for path in sorted((trial_root / 'work').glob('*/grafl_stats.csv')):
        previous: dict[str, dict[str, int | None]] = {}
        offsets: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
        last_execs = 0
        execs_offset = 0
        instance_execs = None
        try:
            with path.open(newline='', encoding='utf-8', errors='replace') as handle:
                for row in csv.DictReader(handle):
                    try:
                        time_ms = int(row['time'])
                        name = row['mutator'].strip()
                        values = {
                            field: None if field in _OPTIONAL_FIELDS and row.get(field) is None else int(row[field])
                            for field in _FIELDS
                        }
                        execs = int(row['total_execs'])
                    except (KeyError, TypeError, ValueError, AttributeError):
                        continue
                    if not name or min(value for value in values.values() if value is not None) < 0 or execs < 0:
                        continue
                    if cutoff_ms is not None and time_ms > cutoff_ms:
                        continue
                    if execs < last_execs:
                        execs_offset += last_execs
                    last_execs = execs
                    instance_execs = execs_offset + execs
                    old = previous.get(name)
                    if old is not None and any(
                        (value := values[field]) is not None and (before := old[field]) is not None and value < before
                        for field in _FIELDS
                    ):
                        for field in _FIELDS:
                            offsets[name][field] += old[field] or 0
                    previous[name] = values
        except OSError:
            continue
        if instance_execs is None:
            continue
        found = True
        total_execs += instance_execs
        by_instance[path.parent.name] = {}
        for name, values in previous.items():
            corrected = {field: None if (value := values[field]) is None else offsets[name][field] + value for field in _FIELDS}
            for field, value in corrected.items():
                total = totals[name][field]
                totals[name][field] = None if value is None or total is None else total + value
            by_instance[path.parent.name][name] = corrected['new_entries'] or 0
    return {name: dict(values) for name, values in totals.items()}, total_execs if found else None, by_instance


def get_custom_metrics(
    trial_root: Path,
    *,
    snapshot_dir: Path,
    cutoff_elapsed_s: int | None = None,
) -> dict[str, Any] | None:
    '''Return interval filename events and as-of GRAFL process counters.'''
    events: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
    queue_by_instance: dict[str, int] = defaultdict(int)
    for kind, directory in (('entries', 'corpus'), ('crashes', 'crashes')):
        root = snapshot_dir / directory
        if not root.is_dir():
            continue
        for path in root.rglob('*'):
            if not path.is_file():
                continue
            parsed = parse_afl_name(path.name)
            if parsed is None:
                continue
            name, cov, _ = parsed
            events[name][kind] += 1
            if kind == 'entries':
                events[name]['cov_entries'] += int(cov)
                queue_by_instance[path.relative_to(root).parts[0] if len(path.relative_to(root).parts) > 1 else 'default'] += 1

    cutoff_ms = None if cutoff_elapsed_s is None else max(0, cutoff_elapsed_s) * 1000
    hangs_total: dict[str, int] = defaultdict(int)
    raw_events_total: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
    raw_queue_by_instance: dict[str, int] = defaultdict(int)
    for kind, directory in (('entries', 'queue'), ('crashes', 'crashes')):
        for root in (trial_root / 'work').glob(f'*/{directory}'):
            if not root.is_dir():
                continue
            for path in root.iterdir():
                if not path.is_file():
                    continue
                parsed = parse_afl_name(path.name)
                if parsed is None or (cutoff_ms is not None and parsed[2] > cutoff_ms):
                    continue
                name, cov, _ = parsed
                raw_events_total[name][kind] += 1
                if kind == 'entries':
                    raw_events_total[name]['cov_entries'] += int(cov)
                    raw_queue_by_instance[root.parent.name] += 1
    for root in (trial_root / 'work').glob('*/hangs'):
        if not root.is_dir():
            continue
        for path in root.iterdir():
            if not path.is_file():
                continue
            parsed = parse_afl_name(path.name)
            if parsed is not None and (cutoff_ms is None or parsed[2] <= cutoff_ms):
                hangs_total[parsed[0]] += 1

    stats, total_execs, stats_by_instance = _read_stats(trial_root, cutoff_ms)
    active_instances = {
        path.name for path in (trial_root / 'work').iterdir()
        if path.is_dir() and any((path / name).exists() for name in ('queue', 'crashes', 'hangs', 'fuzzer_stats'))
    } if (trial_root / 'work').is_dir() else set()
    if active_instances - stats_by_instance.keys():
        stats, total_execs, stats_by_instance = {}, None, {}
    if not events and not raw_events_total and not hangs_total and total_execs is None:
        return None
    return {
        'counts': {name: values['entries'] for name, values in events.items() if values['entries']},
        'events': {name: dict(values) for name, values in events.items()},
        'raw_events_total': {name: dict(values) for name, values in raw_events_total.items()},
        'hangs_total': dict(hangs_total),
        'grafl_stats': stats if total_execs is not None else None,
        'total_execs': total_execs,
        'queue_by_instance': dict(queue_by_instance),
        'raw_queue_by_instance_total': dict(raw_queue_by_instance),
        'stats_by_instance': stats_by_instance,
    }
