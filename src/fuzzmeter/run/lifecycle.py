# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Persist run lifecycle and independent process heartbeat.'''

from __future__ import annotations

import logging
import threading

from pathlib import Path
from types import TracebackType

from ..db import open_db
from ..db import runs as db_runs

LOG = logging.getLogger(__name__)


class RunLifecycle:
    def __init__(self, db_path: Path, run_id: str, *, heartbeat_seconds: int = 30):
        self.db_path = Path(db_path)
        self.run_id = run_id
        self.heartbeat_seconds = heartbeat_seconds
        self._stop = threading.Event()
        self._thread: threading.Thread | None = None
        self._report_failed = False

    def __enter__(self) -> 'RunLifecycle':
        self._thread = threading.Thread(target=self._heartbeat_loop, daemon=True, name='run-heartbeat')
        self._thread.start()
        return self

    def __exit__(self, exc_type: type[BaseException] | None, exc: BaseException | None,
                 _traceback: TracebackType | None) -> None:
        self._stop.set()
        if self._thread is not None:
            self._thread.join()
        status = ('done' if exc is None or self._report_failed else
                  'interrupted' if isinstance(exc, (KeyboardInterrupt, SystemExit)) else 'failed')
        with open_db(self.db_path) as db:
            db_runs.finish(db, run_id=self.run_id, status=status,
                           error=None if status == 'done' else f'{type(exc).__name__}: {exc}')

    def _heartbeat_loop(self) -> None:
        while not self._stop.wait(self.heartbeat_seconds):
            self.heartbeat()

    def heartbeat(self) -> None:
        try:
            with open_db(self.db_path) as db:
                db_runs.heartbeat(db, run_id=self.run_id)
        except Exception:
            LOG.exception('Could not update heartbeat for run %s', self.run_id)

    def phase(self, status: str, *, planned_trials: int | None = None,
              trial_workers: int | None = None, mode: str | None = None,
              snapshot_enabled: bool | None = None, snapshot_every_seconds: int | None = None,
              time_seconds: int | None = None) -> None:
        with open_db(self.db_path) as db:
            db_runs.set_phase(db, run_id=self.run_id, status=status,
                              planned_trials=planned_trials, trial_workers=trial_workers,
                              mode=mode, snapshot_enabled=snapshot_enabled,
                              snapshot_every_seconds=snapshot_every_seconds,
                              time_seconds=time_seconds)

    def report_failed(self, message: str) -> None:
        with open_db(self.db_path) as db:
            db_runs.set_report_error(db, run_id=self.run_id, error=message)
        self._report_failed = True
