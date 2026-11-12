# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Schedule snapshot collection for live and replay trial instances.'''

from __future__ import annotations

import logging
import math
import queue
import threading
import time

from collections import deque
from collections.abc import Callable, Sequence
from dataclasses import dataclass, replace
from pathlib import Path

from ..db import DB
from ..db import snapshot as db_snapshot
from ..docker import DockerRuntime
from ..trial.models import ReplayTrialInstance, TrialInstance
from .collector import collect_snapshots
from .coverage import process_snapshot_coverage
from .progress import SnapshotProgress
from .resource_telemetry import ResourceTelemetryCollector

LOG = logging.getLogger(__name__)


class SnapshotProcessingError(RuntimeError):
    '''Report a fatal snapshot measurement failure to the run coordinator.'''


@dataclass(frozen=True)
class SnapshotData:
    tick_idx: int
    end_ts: int
    render_heavy: bool
    trials: tuple[TrialInstance, ...]
    campaign_trials: tuple[TrialInstance, ...]
    final_trials: tuple[TrialInstance, ...] = ()


class SnapshotScheduler:
    '''Schedule periodic snapshot collection for active trials.'''

    def __init__(
        self,
        *,
        db_path: Path,
        run_dir: Path,
        run_id: str,
        campaign_seconds: int,
        every_seconds: int,
        docker_runtime: DockerRuntime,
        coverage_export_every: int = 1,
        jobs: int = 4,
        parallel_jobs: int = 0,
        total_trials: int = 0,
        trial_workers: int = 0,
        stop_event: threading.Event | None = None,
        on_trial_finalized: Callable[[TrialInstance], None] | None = None,
    ) -> None:
        self.stop_event = stop_event
        self.on_trial_finalized = on_trial_finalized
        self.db_path = Path(db_path)
        self.run_dir = Path(run_dir)
        self.run_id = run_id
        self.campaign_seconds = campaign_seconds
        self.every_seconds = every_seconds
        self.coverage_export_every = coverage_export_every
        self.jobs = jobs
        self.parallel_jobs = parallel_jobs
        self.total_trials = total_trials
        self.trial_workers = trial_workers
        self.docker_runtime = docker_runtime
        self.start_ts = int(time.time())

        self._active: dict[str, TrialInstance] = {}
        self._campaign_trials: dict[str, TrialInstance] = {}
        self._trial_cpus: dict[str, str] = {}
        self._next_periodic_ts: dict[str, int] = {}
        self._completed: deque[tuple[TrialInstance, int]] = deque()
        self._stop = False

        self._lock = threading.Lock()
        self._tick_lock = threading.Lock()
        self._tick_seq_lock = threading.Lock()
        self._fatal_lock = threading.Lock()
        self._wake_event = threading.Event()
        self._tick_queue: queue.Queue[SnapshotData | None] = queue.Queue()
        self._fatal_error: BaseException | None = None
        self._next_tick_idx: int | None = None
        self._scheduled_ticks = 0
        self._processed_ticks = 0
        self._progress = SnapshotProgress(
            total_seconds=self.campaign_seconds,
            enabled=LOG.isEnabledFor(logging.INFO),
            total_trials=total_trials,
            trial_workers=trial_workers,
        )

        self._resource_telemetry = ResourceTelemetryCollector()

    def register(self, trial: TrialInstance, *, cpus: str | None = None) -> None:
        '''Register an active trial, and the CPUs it is pinned to, for future snapshots.'''
        trial_key = trial.config.trial_key
        next_due_ts = trial.start_ts + self.every_seconds
        campaign_end_ts = trial.start_ts + self.campaign_seconds
        with self._lock:
            self._active[trial_key] = trial
            self._campaign_trials[trial_key] = trial
            if cpus:
                self._trial_cpus[trial_key] = cpus
            if next_due_ts < campaign_end_ts:
                self._next_periodic_ts[trial_key] = next_due_ts
            else:
                self._next_periodic_ts.pop(trial_key, None)

    def unregister(self, trial_id: str, *, completed: bool = False) -> None:
        '''Remove a trial and queue its final snapshot after a successful stop.'''
        with self._lock:
            trial = self._active.pop(trial_id, None)
            self._next_periodic_ts.pop(trial_id, None)
            if completed and trial is not None:
                self._completed.append((trial, int(time.time())))
        self._wake_event.set()

    def stop(self) -> None:
        '''Request the scheduler loop to stop after pending work.'''
        self._stop = True
        self._wake_event.set()

    def raise_if_failed(self) -> None:
        '''Raise a fatal background processing error in the caller thread.'''
        with self._fatal_lock:
            error = self._fatal_error
        if error is not None:
            raise SnapshotProcessingError(f'Snapshot measurement failed: {error}') from error

    def _set_fatal_error(self, exc: BaseException) -> None:
        with self._fatal_lock:
            if self._fatal_error is None:
                self._fatal_error = exc
        self._stop = True
        self._wake_event.set()
        if self.stop_event is not None:
            self.stop_event.set()

    @property
    def _shutting_down(self) -> bool:
        '''Report whether the whole run is being interrupted externally.

        The signal handler sets the shared stop event before it sweeps the
        containers, so consulting it is what lets a tick that a sweep killed be
        recorded as aborted rather than as a measurement failure.
        '''
        return self.stop_event is not None and self.stop_event.is_set()

    def _record_tick_error(self, db: DB, *, tick_idx: int, exc: BaseException) -> None:
        '''Persist a tick error as aborted while stopping and as failed otherwise.'''
        error = f'{type(exc).__name__}: {exc}'
        if self._shutting_down:
            db_snapshot.mark_tick_aborted(db, run_id=self.run_id, idx=tick_idx, error=error)
        else:
            db_snapshot.mark_tick_failed(db, run_id=self.run_id, idx=tick_idx, error=error)
        db.commit()

    def run_loop(self) -> None:
        '''Run the snapshot scheduler until the campaign ends or stop is requested.'''
        db = DB.open(self.db_path)
        worker = threading.Thread(target=self._tick_worker_loop, name='snapshot-tick-worker')
        worker.start()
        try:
            start_time = time.time()
            LOG.info(
                'Start fuzzing at %s, campaign_seconds=%s, every_seconds=%s',
                time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(start_time)),
                self.campaign_seconds,
                self.every_seconds,
            )
            while True:
                now = time.time()
                self._update_run_progress(now_ts=int(now))
                due_snapshots, next_due_ts = self._due_periodic_snapshots(now_ts=int(now))
                for ts, trials in due_snapshots:
                    self._schedule_periodic_tick(
                        db=db,
                        tick_idx=self._allocate_tick_idx(db),
                        ts=ts,
                        trials=trials,
                    )
                self._schedule_completed_ticks(db)

                if self._stop:
                    break
                wait_seconds = 1.0 if next_due_ts is None else max(0.0, float(next_due_ts) - now)
                self._wake_event.wait(wait_seconds)
                self._wake_event.clear()
        except Exception as exc:
            self._set_fatal_error(exc)
            LOG.exception('Snapshot scheduler failed')
        finally:
            self._tick_queue.put(None)
            worker.join()
            with self._fatal_lock:
                fatal_error = self._fatal_error
            if fatal_error is not None:
                self._abort_pending_ticks(db, pending=deque(), cause=fatal_error)
            db.close()
            self._progress.close()

    def _active_trials(self) -> list[TrialInstance]:
        with self._lock:
            return list(self._active.values())

    def _campaign_trial_snapshots(self) -> tuple[TrialInstance, ...]:
        with self._lock:
            return tuple(self._campaign_trials.values())

    def _replay_trials(self) -> list[ReplayTrialInstance]:
        with self._lock:
            return [trial for trial in self._active.values() if isinstance(trial, ReplayTrialInstance)]

    def _active_trials_count(self) -> int:
        with self._lock:
            return len(self._active)

    def _tick_resources(self) -> tuple[int, DockerRuntime]:
        '''Return the tick's job budget and measurement runtime after reclaiming final-wave trial slots.

        Once the last trial has started, no trial takes the slot of a finished one again, so the
        measurement gets its jobs and also the CPUs it was pinned to; more jobs on the same CPUs
        would only share them.
        '''
        with self._lock:
            if not self.total_trials or len(self._campaign_trials) < self.total_trials:
                return self.jobs, self.docker_runtime
            jobs = max(self.jobs, self.parallel_jobs - len(self._active))
            freed_cpus = [cpus for key, cpus in self._trial_cpus.items() if key not in self._active]
        measurement_cpus = self.docker_runtime.measurement_cpus
        if not measurement_cpus or not freed_cpus:
            return jobs, self.docker_runtime
        return jobs, replace(self.docker_runtime, measurement_cpus=','.join([measurement_cpus, *freed_cpus]))

    def _update_run_progress(self, *, now_ts: int) -> None:
        '''Refresh campaign and current-wave progress from registered trials.'''
        with self._lock:
            started_trials = list(self._campaign_trials.values())
            active_trials = list(self._active.values())

        if self.total_trials > self.trial_workers > 0:
            started = len(started_trials)
            active = len(active_trials)
            completed = started - active
            queued = max(0, self.total_trials - started)
            wave_count = (self.total_trials + self.trial_workers - 1) // self.trial_workers
            wave_idx = min(wave_count, max(1, (max(started, 1) - 1) // self.trial_workers + 1))
            wave_start = self.start_ts
            wave_trials = started_trials[(wave_idx - 1) * self.trial_workers:wave_idx * self.trial_workers]
            if wave_trials:
                wave_start = min(trial.start_ts for trial in wave_trials)
            remaining_work = sum(
                max(0, trial.start_ts + trial.config.trial_timeout - now_ts)
                for trial in active_trials
            ) + queued * self.campaign_seconds
            longest_active = max(
                (trial.start_ts + trial.config.trial_timeout - now_ts for trial in active_trials),
                default=0,
            )
            remaining_seconds = max(
                longest_active,
                (remaining_work + self.trial_workers - 1) // self.trial_workers,
            )
            self._progress.update_campaign(
                completed=completed,
                active=active,
                queued=queued,
                remaining_seconds=remaining_seconds,
            )
        else:
            wave_idx = wave_count = 1
            wave_start = self.start_ts
            active = len(active_trials)

        self._progress.update_run(
            elapsed_seconds=max(0, now_ts - wave_start),
            total_seconds=self.campaign_seconds,
            tick_idx=self._scheduled_ticks,
            active_trials=active,
            wave_idx=wave_idx,
            wave_count=wave_count,
        )

    def _due_periodic_snapshots(self, *, now_ts: int) -> tuple[list[tuple[int, tuple[TrialInstance, ...]]], int | None]:
        due_by_ts: dict[int, list[TrialInstance]] = {}
        with self._lock:
            for trial_key, scheduled_ts in list(self._next_periodic_ts.items()):
                trial = self._active.get(trial_key)
                if trial is None:
                    self._next_periodic_ts.pop(trial_key, None)
                    continue
                campaign_end_ts = trial.start_ts + self.campaign_seconds
                next_scheduled_ts = scheduled_ts
                while next_scheduled_ts <= now_ts and next_scheduled_ts < campaign_end_ts:
                    due_by_ts.setdefault(next_scheduled_ts, []).append(trial)
                    next_scheduled_ts += self.every_seconds
                if next_scheduled_ts < campaign_end_ts:
                    self._next_periodic_ts[trial_key] = next_scheduled_ts
                else:
                    self._next_periodic_ts.pop(trial_key, None)
            next_due_ts = min(self._next_periodic_ts.values()) if self._next_periodic_ts else None

        return [
            (ts, tuple(trials))
            for ts, trials in sorted(due_by_ts.items(), key=lambda item: item[0])
        ], next_due_ts

    def _schedule_periodic_tick(
        self,
        *,
        db: DB,
        tick_idx: int,
        ts: int,
        trials: tuple[TrialInstance, ...],
    ) -> None:
        db_snapshot.insert_tick(db, run_id=self.run_id, idx=tick_idx, ts=ts)
        self._resource_telemetry.collect(db=db, tick_idx=tick_idx, ts=ts, active_trials=list(trials))
        db.commit()
        self._schedule_tick(
            tick_idx=tick_idx,
            ts=ts,
            render_heavy=False,
            trials=trials,
            campaign_trials=self._campaign_trial_snapshots(),
        )
        LOG.debug(
            'Scheduled snapshot tick %s at %s with %s active trials',
            tick_idx,
            time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(time.time())),
            len(trials),
        )

    def _schedule_completed_ticks(self, db: DB) -> None:
        with self._lock:
            completed = tuple(self._completed)
            self._completed.clear()
            campaign_trials = tuple(self._campaign_trials.values())
        for trial, ts in completed:
            tick_idx = self._allocate_tick_idx(db)
            db_snapshot.insert_tick(db, run_id=self.run_id, idx=tick_idx, ts=ts)
            self._resource_telemetry.collect(db=db, tick_idx=tick_idx, ts=ts, active_trials=[trial])
            db.commit()
            self._schedule_tick(
                tick_idx=tick_idx,
                ts=ts,
                render_heavy=True,
                trials=(trial,),
                campaign_trials=campaign_trials,
                final_trials=(trial,),
            )

    def _process_tick(self, *, db: DB, items: Sequence[SnapshotData], replay_mode: bool) -> None:
        '''Measure the trial snapshots of the given ticks in one pass.

        Every trial snapshot keeps its own tick and time; only the work is shared, so the
        campaign coverage of a case is merged once per pass rather than once per tick.
        '''
        last = items[-1]
        jobs, docker_runtime = self._tick_resources()
        render_heavy = any(item.render_heavy for item in items)
        write_export = render_heavy or (
            self.coverage_export_every > 0
            and any(item.tick_idx % self.coverage_export_every == 0 for item in items)
        )
        self._update_run_progress(now_ts=int(time.time()))

        snapshots = collect_snapshots(
            db_path=self.db_path,
            run_id=self.run_id,
            docker_runtime=docker_runtime,
            due=[(trial, item.tick_idx, item.end_ts) for item in items for trial in item.trials],
            replay_mode=replay_mode,
            jobs=jobs,
        )

        if snapshots or write_export:
            cur_time = time.time()
            process_snapshot_coverage(
                db=db,
                run_dir=self.run_dir,
                run_id=self.run_id,
                tick_idx=last.tick_idx,
                ts=max(item.end_ts for item in items),
                jobs=jobs,
                snapshots=snapshots,
                # Trials only join the campaign, so the latest tick knows all of them.
                campaign_trials=last.campaign_trials,
                docker_runtime=docker_runtime,
                write_export=write_export,
                progress=self._progress,
            )
            db.commit()
            LOG.debug('Replay of %s tick finished in %.1f seconds', last.tick_idx, time.time() - cur_time)

        for item in items:
            db_snapshot.mark_tick_completed(db, run_id=self.run_id, idx=item.tick_idx)
        db.commit()
        self._processed_ticks += len(items)
        self._update_scheduler_progress(ts=last.end_ts)
        if not replay_mode and self.on_trial_finalized is not None:
            for item in items:
                for trial in item.final_trials:
                    self.on_trial_finalized(trial)

    def _allocate_tick_idx(self, db: DB) -> int:
        with self._tick_seq_lock:
            if self._next_tick_idx is None:
                self._next_tick_idx = db_snapshot.get_next_tick_idx(db, run_id=self.run_id)
            tick_idx = self._next_tick_idx
            self._next_tick_idx += 1
            return tick_idx

    def _tick_worker_loop(self) -> None:
        db = DB.open(self.db_path)
        pending: deque[SnapshotData] = deque()
        stopping = False
        try:
            while pending or not stopping:
                if not pending:
                    snapshot_item = self._tick_queue.get()
                    if snapshot_item is None:
                        break
                    pending.append(snapshot_item)
                # Ticks that came due while the previous pass ran are measured together.
                while not stopping:
                    try:
                        snapshot_item = self._tick_queue.get_nowait()
                    except queue.Empty:
                        break
                    if snapshot_item is None:
                        stopping = True
                    else:
                        pending.append(snapshot_item)
                items = _next_pass(pending)
                tick_ids = [item.tick_idx for item in items]
                try:
                    with self._tick_lock:
                        LOG.debug(
                            'Starting snapshot processing for ticks %s after %s seconds',
                            tick_ids,
                            max(0, items[0].end_ts - self.start_ts),
                        )
                        self._process_tick(db=db, items=items, replay_mode=False)
                        LOG.debug('Finished snapshot processing for ticks %s', tick_ids)
                except Exception as exc:
                    for tick_idx in tick_ids:
                        self._record_tick_error(db, tick_idx=tick_idx, exc=exc)
                    LOG.exception('Error during snapshot ticks %s', tick_ids)
                    if not self._shutting_down:
                        self._set_fatal_error(exc)
                        self._abort_pending_ticks(db, pending=pending, cause=exc)
                        break
        finally:
            db.close()

    def _abort_pending_ticks(self, db: DB, *, pending: deque[SnapshotData], cause: BaseException) -> None:
        '''Mark the ticks that cannot run after a fatal measurement error.'''
        while True:
            try:
                queued = self._tick_queue.get_nowait()
            except queue.Empty:
                break
            if queued is None:
                break
            pending.append(queued)
        for item in pending:
            db_snapshot.mark_tick_aborted(
                db,
                run_id=self.run_id,
                idx=item.tick_idx,
                error=f'Not processed after {type(cause).__name__}: {cause}',
            )
        db.commit()

    def _schedule_tick(
        self,
        *,
        tick_idx: int,
        ts: int,
        render_heavy: bool,
        trials: tuple[TrialInstance, ...],
        campaign_trials: tuple[TrialInstance, ...],
        final_trials: tuple[TrialInstance, ...] = (),
    ) -> None:
        self._tick_queue.put(
            SnapshotData(
                tick_idx=tick_idx,
                end_ts=ts,
                render_heavy=render_heavy,
                trials=trials,
                campaign_trials=campaign_trials,
                final_trials=final_trials,
            )
        )
        self._scheduled_ticks += 1
        self._update_scheduler_progress(ts=ts)

    def _update_scheduler_progress(self, *, ts: int) -> None:
        self._progress.update_scheduler(
            scheduled_ticks=self._scheduled_ticks,
            processed_ticks=self._processed_ticks,
            lag_seconds=max(0, int(time.time()) - ts),
        )


class ReplaySnapshotScheduler(SnapshotScheduler):
    '''Replay snapshot processing from trial timestamps.'''

    def run_loop(self) -> None:
        '''Run replay snapshot collection.'''
        active_trials = self._replay_trials()

        db = DB.open(self.db_path)
        try:
            tick_schedule = self._build_tick_schedule(active_trials)
            if not tick_schedule:
                LOG.warning('Replay run has no snapshot ticks to process')
                return

            self.start_ts = min(trial.start_ts for trial in active_trials)
            LOG.debug('Start replay snapshot loop with %s ticks', len(tick_schedule))
            # The recorded trials are complete, so every tick sees the whole campaign; only the
            # final snapshots of the trials render the exports.
            pending = deque(
                SnapshotData(
                    tick_idx=self._allocate_tick_idx(db),
                    end_ts=ts,
                    render_heavy=final,
                    trials=tuple(trials),
                    campaign_trials=tuple(active_trials),
                )
                for ts, trials, final in tick_schedule
            )
            while pending and not self._stop:
                items = _next_pass(pending)
                with self._tick_lock:
                    for item in items:
                        db_snapshot.insert_tick(db, run_id=self.run_id, idx=item.tick_idx, ts=item.end_ts)
                        self._scheduled_ticks += 1
                    db.commit()
                    self._update_scheduler_progress(ts=items[-1].end_ts)
                    try:
                        self._process_tick(db=db, items=items, replay_mode=True)
                    except Exception as exc:
                        for item in items:
                            self._record_tick_error(db, tick_idx=item.tick_idx, exc=exc)
                        raise
        finally:
            db.close()
            self._progress.close()

    def _build_tick_schedule(
        self,
        active_trials: Sequence[ReplayTrialInstance],
    ) -> list[tuple[int, list[ReplayTrialInstance], bool]]:
        '''Return the times to snapshot, the trials due then, and whether those are final snapshots.

        Like a live run, every trial is snapshotted on its own period from its own start
        and once more at its end. The trials have all been recorded, so the ticks are not
        ordered by time but by period, then time: the n-th snapshots of all trials, which
        started at whatever time, come next to each other and are measured in one pass,
        and the final snapshots of all trials come last.
        '''
        due: dict[tuple[float, int], list[ReplayTrialInstance]] = {}
        for trial in active_trials:
            end_ts = max(trial.end_ts, trial.start_ts)
            if self.every_seconds > 0:
                periodic = range(trial.start_ts + self.every_seconds, end_ts, self.every_seconds)
                for period, ts in enumerate(periodic, 1):
                    due.setdefault((period, ts), []).append(trial)
            due.setdefault((math.inf, end_ts), []).append(trial)
        return [(ts, trials, period == math.inf) for (period, ts), trials in sorted(due.items())]


def _next_pass(pending: deque[SnapshotData]) -> list[SnapshotData]:
    '''Take ticks from the front of the queue while they snapshot different trials.

    A trial's snapshots build on each other, so a trial that is due again waits for the
    next pass; taking the ticks in order keeps every trial's snapshots in order.
    '''
    items = [pending.popleft()]
    trial_keys = {trial.config.trial_key for trial in items[0].trials}
    while pending:
        keys = {trial.config.trial_key for trial in pending[0].trials}
        if not keys.isdisjoint(trial_keys):
            break
        items.append(pending.popleft())
        trial_keys |= keys
    return items
