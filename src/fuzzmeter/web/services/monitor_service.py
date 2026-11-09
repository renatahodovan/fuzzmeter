# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Read small, current run facts for remote monitoring.'''

from __future__ import annotations

import logging
import math
import shutil
import socket
import time

from collections.abc import Iterable
from pathlib import Path
from urllib.parse import quote

from ...db.report_views import ReportingDB

RECENT_RUN_SECONDS = 24 * 60 * 60
LOG = logging.getLogger(__name__)


def monitor_payload(run_dirs: Iterable[Path]) -> dict:
    runs = []
    for run_dir in run_dirs:
        try:
            runs.extend(_monitor_run_payload((run_dir,))['runs'])
        except Exception as exc:
            LOG.exception('Could not read monitor data from %s', run_dir)
            name = Path(run_dir).name
            runs.append({'directory_name': name, 'status': None,
                         'report_link': f'run/{quote(name, safe="")}',
                         'error': f'{type(exc).__name__}: {exc}'})
    return {'hostname': socket.gethostname(), 'now_ts': int(time.time()), 'runs': runs}


def _monitor_run_payload(run_dirs: Iterable[Path]) -> dict:
    now = int(time.time())
    runs = []
    for candidate in run_dirs:
        run_dir = Path(candidate)
        with ReportingDB(run_dir / 'fuzzmeter.db') as db:
            rows = db.rows('SELECT run_id, status, ended_ts FROM runs ORDER BY created_ts DESC LIMIT 1')
            if not rows:
                continue
            row = rows[0]
            run_id = str(row['run_id'])
            item = {
                'directory_name': run_dir.name,
                'status': row['status'],
                'report_link': f'run/{quote(run_dir.name, safe="")}',
            }
            ended_ts = row['ended_ts']
            if ended_ts is not None and now - int(ended_ts) > RECENT_RUN_SECONDS:
                runs.append(item)
                continue
            row.update(db.rows('''SELECT heartbeat_ts, error, report_error, planned_trials,
                trial_workers, mode, snapshot_enabled, snapshot_every_seconds,
                time_seconds, tmpfs_run_dir FROM runs WHERE run_id=?''', (run_id,))[0])

            counts = {str(r['status'] or ''): int(r['count']) for r in db.rows(
                'SELECT status, COUNT(*) count FROM trials WHERE run_id=? GROUP BY status', (run_id,))}
            trial_count = sum(counts.values())
            running = counts.get('running', 0)
            completed = counts.get('done', 0)
            interrupted = counts.get('interrupted', 0)
            failed = sum(count for status, count in counts.items() if status.startswith('failed'))
            non_progressing = 0
            comparable = 0
            if row['mode'] == 'live' and running:
                samples = db.rows('''
                    WITH recent AS (
                      SELECT s.trial_id, s.execs_done,
                             ROW_NUMBER() OVER (PARTITION BY s.trial_id ORDER BY s.idx DESC) AS n
                      FROM snapshots s
                      JOIN trials t ON t.trial_id=s.trial_id
                      JOIN snapshot_ticks st ON st.run_id=t.run_id AND st.idx=s.idx
                      WHERE t.run_id=? AND t.status='running' AND st.status='completed'
                    )
                    SELECT trial_id, execs_done, n FROM recent WHERE n<=2
                ''', (run_id,))
                by_trial: dict[int, dict[int, int | None]] = {}
                for sample in samples:
                    by_trial.setdefault(int(sample['trial_id']), {})[int(sample['n'])] = sample['execs_done']
                for pair in by_trial.values():
                    if 1 in pair and 2 in pair and pair[1] is not None and pair[2] is not None:
                        comparable += 1
                        non_progressing += int(pair[1] <= pair[2])

            ticks = db.rows('''SELECT
                SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END) pending,
                MIN(CASE WHEN status='pending' THEN ts END) oldest_pending_ts,
                MAX(CASE WHEN status='completed' THEN ts END) last_completed_ts,
                SUM(CASE WHEN status='failed' THEN 1 ELSE 0 END) failed
                FROM snapshot_ticks WHERE run_id=?''', (run_id,))[0]
            memory_percent = db.scalar('''
                SELECT MAX(rt.memory_percent) FROM resource_telemetry rt
                JOIN trials t ON t.trial_id=rt.trial_id
                WHERE t.run_id=? AND t.status='running'
                  AND rt.idx=(SELECT MAX(rt2.idx) FROM resource_telemetry rt2 WHERE rt2.trial_id=t.trial_id)
            ''', (run_id,))

            storage: dict = {'output': None, 'tmpfs': None}
            try:
                usage = shutil.disk_usage(run_dir)
                storage['output'] = {'total_bytes': usage.total, 'free_bytes': usage.free}
            except OSError as exc:
                storage['output'] = {'total_bytes': None, 'free_bytes': None, 'error': str(exc)}
            tmpfs_dir = row['tmpfs_run_dir']
            if tmpfs_dir:
                path = Path(tmpfs_dir)
                tmpfs: dict = {'path': str(path), 'exists': False, 'nonempty': False,
                               'total_bytes': None, 'free_bytes': None, 'mem_available_bytes': None}
                try:
                    tmpfs['exists'] = path.is_dir()
                    if path.is_dir():
                        tmpfs['nonempty'] = any(path.iterdir())
                        usage = shutil.disk_usage(path)
                        tmpfs['total_bytes'], tmpfs['free_bytes'] = usage.total, usage.free
                    meminfo = Path('/proc/meminfo')
                    if meminfo.is_file():
                        for line in meminfo.read_text(encoding='ascii').splitlines():
                            if line.startswith('MemAvailable:'):
                                tmpfs['mem_available_bytes'] = int(line.split()[1]) * 1024
                                break
                except (OSError, ValueError) as exc:
                    tmpfs['error'] = str(exc)
                storage['tmpfs'] = tmpfs

            planned = row['planned_trials']
            workers = row['trial_workers']
            duration = row['time_seconds']
            first_start = db.scalar('SELECT MIN(started_ts) FROM trials WHERE run_id=?', (run_id,))
            expected_end = None
            if row['mode'] == 'live' and planned and workers and duration and first_start:
                expected_end = int(first_start) + math.ceil(int(planned) / int(workers)) * int(duration)
            item.update({
                'run_id': run_id,
                'mode': row['mode'],
                'heartbeat_age_seconds': None if row['heartbeat_ts'] is None else max(0, now - int(row['heartbeat_ts'])),
                'ended_ts': ended_ts,
                'error': row['error'],
                'report_error': row['report_error'],
                'expected_end_ts': expected_end,
                'trials': {'planned': planned, 'recorded': trial_count, 'running': running,
                           'done': completed, 'interrupted': interrupted, 'failed': failed,
                           'comparable': comparable if row['mode'] == 'live' else None,
                           'non_progressing': non_progressing if row['mode'] == 'live' else None},
                'snapshots': {'enabled': bool(row['snapshot_enabled']) if row['snapshot_enabled'] is not None else None,
                              'every_seconds': row['snapshot_every_seconds'],
                              'pending': int(ticks['pending'] or 0),
                              'oldest_pending_age_seconds': None if ticks['oldest_pending_ts'] is None else
                              max(0, now - int(ticks['oldest_pending_ts'])),
                              'last_completed_ts': ticks['last_completed_ts'],
                              'failed': int(ticks['failed'] or 0)},
                'max_memory_percent': memory_percent,
                'bugs': int(db.scalar('SELECT COUNT(*) FROM bugs WHERE run_id=?', (run_id,)) or 0),
                'storage': storage,
            })
            runs.append(item)
    return {'hostname': socket.gethostname(), 'now_ts': now, 'runs': runs}
