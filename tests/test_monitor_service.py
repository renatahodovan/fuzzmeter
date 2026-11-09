# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Focused monitor payload tests with real SQLite run data.'''

import tempfile
import time
import unittest

from pathlib import Path

from fuzzmeter.db import ensure_schema, open_db
from fuzzmeter.db import runs as db_runs
from fuzzmeter.web.services.monitor_service import monitor_payload


class MonitorServiceTest(unittest.TestCase):
    def test_unreadable_run_does_not_hide_healthy_run(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            broken = root / 'broken'
            broken.mkdir()
            (broken / 'fuzzmeter.db').touch()
            healthy = root / 'healthy'
            healthy.mkdir()
            with open_db(healthy / 'fuzzmeter.db') as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='healthy', created_ts=int(time.time()), config_src='x')
            runs = monitor_payload([broken, healthy])['runs']

            self.assertEqual(['broken', 'healthy'], [run['directory_name'] for run in runs])
            self.assertIn('error', runs[0])
            self.assertEqual('preparing', runs[1]['status'])

    def test_monitor_reports_progress_and_preserved_tmpfs(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            run_dir = root / 'run'
            run_dir.mkdir()
            ram = root / 'ram' / 'run-id'
            ram.mkdir(parents=True)
            (ram / 'unarchived').touch()
            with open_db(run_dir / 'fuzzmeter.db') as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='run-id', created_ts=int(time.time()),
                                   config_src='x', tmpfs_run_dir=str(ram))
                db.exec("UPDATE runs SET status='failed', planned_trials=2, mode='live', "
                        "snapshot_enabled=1, snapshot_every_seconds=30, trial_workers=1")
                db.exec("INSERT INTO trials(run_id, fuzzer, benchmark, fuzz_target, rep, status, started_ts) "
                        "VALUES('run-id','f','b','t',0,'running',100)")
                db.exec("INSERT INTO snapshot_ticks(run_id, idx, ts, status) "
                        "VALUES('run-id',1,100,'completed'),('run-id',2,130,'completed'),"
                        "('run-id',3,160,'pending')")
                db.exec('INSERT INTO snapshots(trial_id, idx, ts, execs_done) '
                        'VALUES(1,1,100,42),(1,2,130,42)')
            item = monitor_payload([run_dir])['runs'][0]

            self.assertEqual('failed', item['status'])
            self.assertEqual('run/run', item['report_link'])
            self.assertEqual(1, item['trials']['non_progressing'])
            self.assertEqual(1, item['snapshots']['pending'])
            self.assertTrue(item['storage']['tmpfs']['nonempty'])

    def test_old_completed_run_uses_compact_response(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            run_dir = Path(tmp) / 'old'
            run_dir.mkdir()
            with open_db(run_dir / 'fuzzmeter.db') as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='old', created_ts=1, config_src='x')
                db.exec("UPDATE runs SET status='done', ended_ts=2")
            item = monitor_payload([run_dir])['runs'][0]

            self.assertEqual({'directory_name': 'old', 'status': 'done',
                              'report_link': 'run/old'}, item)

    def test_replay_has_no_live_progress_or_finish_estimate(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            run_dir = Path(tmp) / 'replay'
            run_dir.mkdir()
            with open_db(run_dir / 'fuzzmeter.db') as db:
                ensure_schema(db)
                db_runs.upsert_run(db, run_id='replay', created_ts=int(time.time()), config_src='x')
                db.exec("UPDATE runs SET mode='replay', status='running', planned_trials=1, "
                        "trial_workers=1, time_seconds=60, snapshot_enabled=1")
            item = monitor_payload([run_dir])['runs'][0]

            self.assertIsNone(item['expected_end_ts'])
            self.assertIsNone(item['trials']['non_progressing'])
            self.assertTrue(item['snapshots']['enabled'])
