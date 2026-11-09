# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Persist top-level run rows in the database.'''

from __future__ import annotations

import time

from .base import DB


def upsert_run(
    db: DB,
    *,
    run_id: str,
    created_ts: int,
    config_src: str,
    label: str | None = None,
    tmpfs_run_dir: str | None = None,
) -> None:
    '''Insert or replace one run row.'''

    db.exec(
        '''INSERT OR REPLACE INTO runs(run_id, created_ts, config_src, label, heartbeat_ts, tmpfs_run_dir)
           VALUES(?,?,?,?,?,?)''',
        (run_id, created_ts, config_src, label, int(time.time()), tmpfs_run_dir),
    )


def heartbeat(db: DB, *, run_id: str) -> None:
    db.exec('UPDATE runs SET heartbeat_ts=? WHERE run_id=?', (int(time.time()), run_id))


def set_phase(db: DB, *, run_id: str, status: str, planned_trials: int | None = None,
              trial_workers: int | None = None, mode: str | None = None,
              snapshot_enabled: bool | None = None, snapshot_every_seconds: int | None = None,
              time_seconds: int | None = None) -> None:
    db.exec(
        '''UPDATE runs SET status=?, heartbeat_ts=?,
           planned_trials=COALESCE(?, planned_trials),
           trial_workers=COALESCE(?, trial_workers), mode=COALESCE(?, mode),
           snapshot_enabled=COALESCE(?, snapshot_enabled),
           snapshot_every_seconds=COALESCE(?, snapshot_every_seconds),
           time_seconds=COALESCE(?, time_seconds) WHERE run_id=?''',
        (status, int(time.time()), planned_trials, trial_workers, mode,
         None if snapshot_enabled is None else int(snapshot_enabled),
         snapshot_every_seconds, time_seconds, run_id),
    )


def finish(db: DB, *, run_id: str, status: str, error: str | None = None) -> None:
    now = int(time.time())
    db.exec('UPDATE runs SET status=?, ended_ts=?, heartbeat_ts=?, error=? WHERE run_id=?',
            (status, now, now, error, run_id))


def set_report_error(db: DB, *, run_id: str, error: str) -> None:
    db.exec('UPDATE runs SET report_error=? WHERE run_id=?', (error, run_id))
