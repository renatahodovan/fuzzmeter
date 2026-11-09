# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Run-level monitoring state survives failures independently of trials.'''

import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch

from fuzzmeter.db import ensure_schema, open_db
from fuzzmeter.db import runs as db_runs
from fuzzmeter.run.lifecycle import RunLifecycle


class RunLifecycleTest(unittest.TestCase):
    def test_lifecycle_records_phase_and_completion(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'run.db'
            with open_db(path) as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='run', created_ts=1, config_src='x')
            with RunLifecycle(path, 'run', heartbeat_seconds=60) as lifecycle:
                lifecycle.phase('running', planned_trials=3, trial_workers=2,
                                mode='live', snapshot_enabled=True, snapshot_every_seconds=30,
                                time_seconds=120)
                with open_db(path) as db:
                    row = db.q1('SELECT status, planned_trials, trial_workers, heartbeat_ts FROM runs')
                    self.assertEqual(('running', 3, 2),
                                     (row['status'], row['planned_trials'], row['trial_workers']))
                    self.assertIsNotNone(row['heartbeat_ts'])
            with open_db(path) as db:
                row = db.q1('SELECT status, ended_ts FROM runs')
                self.assertEqual('done', row['status'])
                self.assertIsNotNone(row['ended_ts'])

    def test_heartbeat_write_failure_does_not_interrupt_run(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'run.db'
            with open_db(path) as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='run', created_ts=1, config_src='x')
            with RunLifecycle(path, 'run', heartbeat_seconds=60) as lifecycle:
                with patch.object(db_runs, 'heartbeat', side_effect=[OSError('locked'), None]) as write:
                    lifecycle.heartbeat()
                    lifecycle.heartbeat()
                    self.assertEqual(2, write.call_count)

    def test_report_failure_keeps_successful_run_done(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'run.db'
            with open_db(path) as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='run', created_ts=1, config_src='x')
            with self.assertRaisesRegex(RuntimeError, 'report'):
                with RunLifecycle(path, 'run', heartbeat_seconds=60) as lifecycle:
                    lifecycle.report_failed('report failed')
                    raise RuntimeError('report failed')
            with open_db(path) as db:
                row = db.q1('SELECT status, report_error FROM runs')
                self.assertEqual('done', row['status'])
                self.assertEqual('report failed', row['report_error'])
