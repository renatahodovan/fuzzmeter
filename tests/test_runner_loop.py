# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Functional tests for the runner and snapshot scheduler main loop.'''

from __future__ import annotations

import os
import tempfile
import threading
import time
import unittest

from concurrent.futures import Future
from pathlib import Path
from unittest.mock import Mock, patch

from fuzzmeter.config import CampaignConfig, CampaignSettings
from fuzzmeter.db import DB, ensure_schema
from fuzzmeter.db import snapshot as db_snapshot
from fuzzmeter.db import trials as db_trials
from fuzzmeter.docker import DockerRuntime
from fuzzmeter.fuzzers.models import OutputPaths
from fuzzmeter.run.runner import (
    _live_resource_plan,
    _run_live_experiment,
    _run_replay_experiment,
    _wait_for_futures,
    run_experiment,
)
from fuzzmeter.snapshot.collector import collect_snapshots
from fuzzmeter.snapshot.scheduler import (
    ReplaySnapshotScheduler,
    SnapshotData,
    SnapshotProcessingError,
    SnapshotScheduler,
)
from fuzzmeter.snapshot.trial_snapshot import TrialCoverageSnapshot
from fuzzmeter.trial.models import ReplayTrialInstance, TrialConfig, TrialInstance, TrialLayout
from fuzzmeter.trial.runner import run_one_trial
from fuzzmeter.trial.runtime import PrematureExitError
from tests.support.trials import make_trial_config


def _trial_config(root: Path, *, rep_idx: int = 0, replay_dir: Path | None = None) -> TrialConfig:
    return make_trial_config(
        fuzzer='aflplusplus',
        fuzzer_impl='aflplusplus',
        benchmark='bench',
        fuzz_target='target',
        fuzz_target_bin=root / f'target-{rep_idx}',
        fuzz_target_input_mode='file',
        fuzz_target_timeout=1.0,
        rep_idx=rep_idx,
        trial_key=f'trial-{rep_idx}',
        output_paths=OutputPaths(
            corpus_roots=(Path('default/queue'),),
            crashes_roots=(Path('default/crashes'),),
        ),
        trial_timeout=300,
        snapshot_preprocess=None,
        replay_dir=replay_dir,
    )


def _bare_trial_instance(
    *,
    db_id: int,
    root: Path,
    start_ts: int,
    rep_idx: int = 0,
    end_ts: int | None = None,
) -> TrialInstance:
    config = _trial_config(root, rep_idx=rep_idx)
    layout = TrialLayout.from_config(trial_dir=root / f'trial-{db_id}', cfg=config)
    trial = TrialInstance(
        db_id=db_id,
        config=config,
        layout=layout,
        container_name=f'container-{db_id}',
        fuzzer_dirs={'aflplusplus': root / 'aflplusplus'},
        start_ts=start_ts,
    )
    if end_ts is None:
        return trial
    return ReplayTrialInstance(
        db_id=trial.db_id,
        config=trial.config,
        layout=trial.layout,
        container_name=trial.container_name,
        fuzzer_dirs=trial.fuzzer_dirs,
        start_ts=trial.start_ts,
        end_ts=end_ts,
    )


def _create_trial_instance(
    *,
    root: Path,
    db_path: Path,
    start_ts: int,
    rep_idx: int = 0,
    end_ts: int | None = None,
) -> TrialInstance:
    db = DB.open(db_path)
    try:
        ensure_schema(db)
        db.exec('INSERT OR IGNORE INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)', ('run', 1, 'config'))
        trial_db_id = db_trials.ensure_trial_row(
            db,
            run_id='run',
            started_ts=start_ts,
            record=db_trials.TrialRecord(
                fuzzer='aflplusplus',
                benchmark='bench',
                fuzz_target='target',
                rep=rep_idx,
                time_seconds=300,
                status='running',
                fuzzer_image='runner',
                build_config_json=None,
                runtime_config_json=None,
            ),
        )
        db.commit()
    finally:
        db.close()

    trial = _bare_trial_instance(
        db_id=trial_db_id,
        root=root,
        start_ts=start_ts,
        rep_idx=rep_idx,
        end_ts=end_ts,
    )
    trial.layout.corpus_dirs[0].mkdir(parents=True, exist_ok=True)
    trial.layout.crashes_dirs[0].mkdir(parents=True, exist_ok=True)
    trial.layout.snapshots_dir.mkdir(parents=True, exist_ok=True)
    return trial


class _SchedulerStub:
    def __init__(self) -> None:
        self.registered = []
        self.unregistered = []
        self.run_calls = 0
        self.stop_calls = 0
        self.failure: BaseException | None = None

    def register(self, trial: TrialInstance, *, cpus: str | None = None) -> None:
        self.registered.append(trial)

    def run_loop(self) -> None:
        self.run_calls += 1

    def stop(self) -> None:
        self.stop_calls += 1

    def unregister(self, trial_id: str, *, completed: bool = False) -> None:
        self.unregistered.append(trial_id)

    def raise_if_failed(self) -> None:
        if self.failure is not None:
            raise SnapshotProcessingError(str(self.failure)) from self.failure


class _ThreadStub:
    def __init__(self, target=None, name=None) -> None:
        self.target = target
        self.name = name
        self.started = False
        self.joined = False

    def start(self) -> None:
        self.started = True

    def join(self) -> None:
        self.joined = True


class _ExecutorStub:
    def __init__(self, max_workers=None) -> None:
        self.max_workers = max_workers

    def submit(self, fn, *args, **kwargs) -> Future:
        future = Future()
        future.set_result(None)
        return future

    def shutdown(self, wait=True, cancel_futures=False) -> None:
        return None


def _write_output(path: Path, content: str, *, mtime_s: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding='utf-8')
    os.utime(path, ns=(mtime_s * 1_000_000_000, mtime_s * 1_000_000_000))


class RunnerLoopTest(unittest.TestCase):
    '''Verify the main loop snapshot behavior without Docker side effects.'''

    def test_first_wave_is_archived_while_second_wave_is_running(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            db_path = root / 'state.db'
            with DB.open(db_path) as db:
                ensure_schema(db)
                db.exec('INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)', ('run', 1, 'config'))
                db.commit()
            ram = root / 'ram'
            ram.mkdir()
            configs = [_trial_config(root, rep_idx=rep) for rep in range(2)]
            second_running = threading.Event()
            telemetry_done = threading.Event()
            coverage_done = threading.Event()

            def run_trial(*, config, scheduler, **kwargs):
                live = ram / config.trial_key / 'fuzz'
                live.mkdir(parents=True)
                (live / 'seed').write_text('data')
                layout = TrialLayout.from_config(trial_dir=root / 'trials' / config.trial_key, cfg=config)
                layout.trial_dir.mkdir(parents=True)
                layout.fuzz_dir.symlink_to(live, target_is_directory=True)
                trial = TrialInstance(config.rep_idx + 1, config, layout, 'container', {}, int(time.time()))
                scheduler.register(trial)
                if config.rep_idx == 1:
                    second_running.set()
                    first_archive = root / 'trials' / configs[0].trial_key / 'fuzz.tar.zst'
                    deadline = time.monotonic() + 2
                    while (not first_archive.is_file() or (ram / configs[0].trial_key).exists()) and time.monotonic() < deadline:
                        time.sleep(0.01)
                    self.assertTrue(first_archive.is_file(), 'first trial was not archived during the second wave')
                    self.assertFalse((ram / configs[0].trial_key).exists())
                scheduler.unregister(config.trial_key, completed=True)

            def run_archive_command(command):
                self.assertTrue(telemetry_done.is_set())
                self.assertTrue(coverage_done.is_set())
                if '-cf' in command:
                    Path(command[command.index('-cf') + 1]).write_bytes(b'archive')

            with patch('fuzzmeter.run.runner.run_one_trial', side_effect=run_trial), \
                 patch('fuzzmeter.trial.tmpfs._run_command', side_effect=run_archive_command), \
                 patch('fuzzmeter.run.runner.cleanup_containers'), \
                 patch('fuzzmeter.run.runner.subprocess.run', return_value=Mock(stdout='')), \
                 patch('fuzzmeter.snapshot.scheduler.collect_snapshots', return_value=[]), \
                 patch('fuzzmeter.snapshot.scheduler.process_snapshot_coverage',
                       side_effect=lambda **kwargs: coverage_done.set()), \
                 patch('fuzzmeter.snapshot.scheduler.ResourceTelemetryCollector.collect',
                       side_effect=lambda **kwargs: telemetry_done.set()):
                _run_live_experiment(
                    db_path=db_path,
                    campaign_config=CampaignConfig(settings=CampaignSettings(
                        parallel_jobs=2, tmpfs_workdir=str(ram)), cases=[]),
                    run_dir=root, run_id='run',
                    docker_runtime=DockerRuntime({}, str(root), '1000:1000', 'run', None, None, tmpfs_run_dir=ram),
                    trial_configs=configs, stop_event=threading.Event(),
                )
            self.assertTrue(second_running.is_set())
            self.assertTrue((root / 'trials' / configs[0].trial_key / 'fuzz.tar.zst').is_file())

    def test_tmpfs_archive_waits_for_scheduler_join_on_success_and_failure(self) -> None:
        for failure in (None, RuntimeError('trial failed'), KeyboardInterrupt()):
            with self.subTest(failure=failure), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                cfg = _trial_config(root)
                live = root / 'ram' / cfg.trial_key / 'fuzz'
                live.mkdir(parents=True)
                link = root / 'trials' / cfg.trial_key / 'work'
                link.parent.mkdir(parents=True)
                link.symlink_to(live)
                scheduler = _SchedulerStub()
                thread = _ThreadStub()
                runtime = DockerRuntime({}, str(root), '1000:1000', 'run', None, None,
                                        tmpfs_run_dir=root / 'ram')
                archived = []

                def archive(path, cpus, thread=thread, scheduler=scheduler, failure=failure, archived=archived):
                    self.assertTrue(thread.joined)
                    self.assertEqual(1, scheduler.stop_calls)
                    archived.append(path)
                    return True

                with patch('fuzzmeter.run.runner.SnapshotScheduler', return_value=scheduler), \
                     patch('fuzzmeter.run.runner.threading.Thread', return_value=thread), \
                     patch('fuzzmeter.run.runner.run_one_trial'), \
                     patch('fuzzmeter.run.runner._wait_for_futures', side_effect=failure), \
                     patch('fuzzmeter.run.runner.cleanup_containers'), \
                     patch('fuzzmeter.run.runner.subprocess.run', return_value=Mock(stdout='')), \
                     patch('fuzzmeter.run.runner.archive_fuzz_dir', side_effect=archive):
                    kwargs = {'db_path': root / 'state.db',
                                  'campaign_config': CampaignConfig(settings=CampaignSettings(parallel_jobs=2, tmpfs_workdir=str(root / 'ram')), cases=[]),
                                  'run_dir': root, 'run_id': 'run', 'docker_runtime': runtime,
                                  'trial_configs': [cfg], 'stop_event': threading.Event()}
                    if failure is None:
                        _run_live_experiment(**kwargs)
                    else:
                        with self.assertRaises(type(failure)):
                            _run_live_experiment(**kwargs)
                self.assertEqual([link], archived)

    def test_live_resource_plan_and_empty_live_run_do_not_create_zero_worker_pool(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=1, snapshot_jobs=0), cases=[])

            self.assertEqual((1, 0), _live_resource_plan(total_jobs=1))
            self.assertEqual((1, 0), _live_resource_plan(total_jobs=1, snapshot_jobs=1))
            self.assertEqual((32, 16), _live_resource_plan(total_jobs=48))
            self.assertEqual((36, 12), _live_resource_plan(total_jobs=48, snapshot_jobs=12))

            result = _run_live_experiment(
                db_path=run_dir / 'state.db',
                campaign_config=config,
                run_dir=run_dir,
                run_id='run',
                docker_runtime=None,
                trial_configs=[],
                stop_event=threading.Event(),
            )

        self.assertEqual(run_dir, result)

    def test_single_live_worker_runs_trials_without_snapshot_scheduler(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=1), cases=[])

            with patch('fuzzmeter.run.runner.SnapshotScheduler') as scheduler_cls, \
                 patch('fuzzmeter.run.runner.run_one_trial') as run_trial, \
                 self.assertLogs('fuzzmeter.run.runner', level='WARNING') as logs:
                result = _run_live_experiment(
                    db_path=run_dir / 'state.db',
                    campaign_config=config,
                    run_dir=run_dir,
                    run_id='run',
                    docker_runtime=None,
                    trial_configs=[_trial_config(run_dir)],
                    stop_event=threading.Event(),
                )

            self.assertEqual(run_dir, result)
            scheduler_cls.assert_not_called()
            run_trial.assert_called_once()
            self.assertIsNone(run_trial.call_args.kwargs['scheduler'])
            self.assertIn('Snapshot collection is disabled', logs.output[0])

    def test_pinned_trials_get_cores_of_their_own(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=8, snapshot_jobs=1, cpus_per_trial=2), cases=[])
            scheduler_kwargs = {}
            ran_on = []

            def _scheduler_factory(**kwargs):
                scheduler_kwargs.update(kwargs)
                return _SchedulerStub()

            with patch('fuzzmeter.run.runner.physical_cores', return_value=[[0, 5], [1, 6], [2, 7], [3, 8], [4, 9]]), \
                 patch('fuzzmeter.run.runner.SnapshotScheduler', side_effect=_scheduler_factory), \
                 patch('fuzzmeter.run.runner.run_one_trial', side_effect=lambda **kwargs: ran_on.append(kwargs['cpus'])):
                _run_live_experiment(
                    db_path=run_dir / 'state.db',
                    campaign_config=config,
                    run_dir=run_dir,
                    run_id='run',
                    docker_runtime=DockerRuntime(fuzzer_dirs={}, out_src=str(run_dir), run_user='1000:1000',
                                                 run_id='run', memory=None, memory_swap=None),
                    trial_configs=[_trial_config(run_dir, rep_idx=rep) for rep in range(4)],
                    stop_event=threading.Event(),
                )

        # The first core, with its hyperthread, is left to the one snapshot job, and the other four
        # make room for two trials of two cores, whatever the job budget would allow.
        self.assertEqual('0,5', scheduler_kwargs['docker_runtime'].measurement_cpus)
        self.assertEqual(2, scheduler_kwargs['trial_workers'])
        self.assertEqual(4, len(ran_on))
        self.assertLessEqual(set(ran_on), {'1,2', '3,4'})

    def test_trials_beyond_the_slots_are_reported_as_waves(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=3, snapshot_jobs=1), cases=[])
            with patch('fuzzmeter.run.runner.SnapshotScheduler', return_value=_SchedulerStub()), \
                 patch('fuzzmeter.run.runner.run_one_trial'), \
                 self.assertLogs('fuzzmeter.run.runner', level='WARNING') as logs:
                _run_live_experiment(
                    db_path=run_dir / 'state.db',
                    campaign_config=config,
                    run_dir=run_dir,
                    run_id='run',
                    docker_runtime=None,
                    trial_configs=[_trial_config(run_dir, rep_idx=rep) for rep in range(3)],
                    stop_event=threading.Event(),
                )

        self.assertTrue(any(
            'The 3 trials run in 2 waves of 2 slots; the last wave runs only 1 trials' in line for line in logs.output
        ))

    def test_pinning_needs_enough_cores_for_one_trial(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=1, cpus_per_trial=3), cases=[])
            with patch('fuzzmeter.run.runner.physical_cores', return_value=[[0], [1]]), \
                 self.assertRaisesRegex(ValueError, 'fewer than run.cpus_per_trial=3'):
                _run_live_experiment(
                    db_path=run_dir / 'state.db',
                    campaign_config=config,
                    run_dir=run_dir,
                    run_id='run',
                    docker_runtime=None,
                    trial_configs=[_trial_config(run_dir)],
                    stop_event=threading.Event(),
                )

    def test_run_experiment_rejects_mixed_live_and_replay_trials(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(), cases=[])
            live_cfg = _trial_config(root, rep_idx=0)
            replay_cfg = _trial_config(root, rep_idx=1, replay_dir=root / 'replay')

            with patch('fuzzmeter.run.runner.prepare_artifacts', return_value={}), \
                 patch('fuzzmeter.run.runner.plan_trials', return_value=[live_cfg, replay_cfg]), \
                 patch('fuzzmeter.run.shutdown.cleanup_containers', return_value=0) as cleanup:
                with self.assertRaisesRegex(RuntimeError, 'Replay trials cannot be mixed'):
                    run_experiment(
                        campaign_config=config,
                        out_root=root / 'out',
                        config_src='config',
                    )
            cleanup.assert_called_once()
            run_db = next((root / 'out').glob('*/fuzzmeter.db'))
            with DB.open(run_db) as db:
                self.assertEqual('failed', db.scalar('SELECT status FROM runs'))

    def test_report_failure_keeps_run_done_and_records_report_error(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=2), cases=[])
            with patch('fuzzmeter.run.runner.prepare_artifacts', return_value={}), \
                 patch('fuzzmeter.run.runner.plan_trials', return_value=[_trial_config(root)]), \
                 patch('fuzzmeter.run.runner._run_live_experiment'), \
                 patch('fuzzmeter.run.runner.write_report', side_effect=RuntimeError('report broken')), \
                 patch('fuzzmeter.run.shutdown.cleanup_containers', return_value=0):
                with self.assertRaisesRegex(RuntimeError, 'report broken'):
                    run_experiment(config, root / 'out', 'config', generate_static_report=True)
            run_db = next((root / 'out').glob('*/fuzzmeter.db'))
            with DB.open(run_db) as db:
                row = db.q1('SELECT status, report_error FROM runs')
                self.assertEqual('done', row['status'])
                self.assertIn('report broken', row['report_error'])

    def test_run_interrupts_are_recorded(self) -> None:
        for interrupt in (KeyboardInterrupt, SystemExit):
            with self.subTest(interrupt=interrupt.__name__), tempfile.TemporaryDirectory() as tmp_dir:
                root = Path(tmp_dir)
                config = CampaignConfig(settings=CampaignSettings(parallel_jobs=2), cases=[])
                with patch('fuzzmeter.run.runner.prepare_artifacts', return_value={}), \
                     patch('fuzzmeter.run.runner.plan_trials', return_value=[_trial_config(root)]), \
                     patch('fuzzmeter.run.runner._run_live_experiment', side_effect=interrupt()), \
                     patch('fuzzmeter.run.shutdown.cleanup_containers', return_value=0):
                    with self.assertRaises(interrupt):
                        run_experiment(config, root / 'out', 'config')
                run_db = next((root / 'out').glob('*/fuzzmeter.db'))
                with DB.open(run_db) as db:
                    self.assertEqual('interrupted', db.scalar('SELECT status FROM runs'))

    def test_replay_run_registers_trials_runs_scheduler_and_marks_done(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            db = DB.open(db_path)
            try:
                ensure_schema(db)
                db.exec('INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)', ('run', 1, 'config'))
                trial_db_ids = [
                    db_trials.ensure_trial_row(
                        db,
                        run_id='run',
                        started_ts=100 + idx,
                        record=db_trials.TrialRecord(
                            fuzzer=f'fuzzer_{idx}',
                            benchmark='bench',
                            fuzz_target='target',
                            rep=idx,
                            time_seconds=300,
                            status='preparing_replay',
                            fuzzer_image='runner',
                            build_config_json=None,
                            runtime_config_json=None,
                        ),
                    )
                    for idx in (1, 2)
                ]
                db.commit()
            finally:
                db.close()

            prepared_trials = [
                _bare_trial_instance(db_id=trial_db_ids[0], root=root, start_ts=101, rep_idx=0, end_ts=160),
                _bare_trial_instance(db_id=trial_db_ids[1], root=root, start_ts=102, rep_idx=1, end_ts=190),
            ]
            scheduler_refs: list[_SchedulerStub] = []

            def _prepare_factory(**kwargs):
                return prepared_trials[kwargs['cfg'].rep_idx]

            def _scheduler_factory(**kwargs):
                scheduler = _SchedulerStub()
                scheduler_refs.append(scheduler)
                self.assertEqual(88, kwargs['campaign_seconds'])
                return scheduler

            with patch('fuzzmeter.run.runner.prepare_replay_trial', side_effect=_prepare_factory), \
                 patch('fuzzmeter.run.runner.ReplaySnapshotScheduler', side_effect=_scheduler_factory):
                result = _run_replay_experiment(
                    db_path=db_path,
                    campaign_config=CampaignConfig(
                        settings=CampaignSettings(parallel_jobs=2, snapshot_every_seconds=30),
                        cases=[],
                    ),
                    run_dir=root,
                    run_id='run',
                    docker_runtime=None,
                    trial_configs=[_trial_config(root, rep_idx=0), _trial_config(root, rep_idx=1)],
                )

            self.assertEqual(root, result)
            self.assertEqual(1, len(scheduler_refs))
            self.assertEqual(
                sorted(trial.config.trial_key for trial in prepared_trials),
                sorted(trial.config.trial_key for trial in scheduler_refs[0].registered),
            )
            self.assertEqual(1, scheduler_refs[0].run_calls)
            self.assertEqual(
                sorted(trial.config.trial_key for trial in prepared_trials),
                sorted(scheduler_refs[0].unregistered),
            )

            db = DB.open(db_path)
            try:
                rows = db.q('SELECT trial_id, status, ended_ts FROM trials ORDER BY trial_id')
            finally:
                db.close()
            self.assertEqual(
                [
                    {'trial_id': trial_db_ids[0], 'status': 'done', 'ended_ts': 160},
                    {'trial_id': trial_db_ids[1], 'status': 'done', 'ended_ts': 190},
                ],
                rows,
            )

    def test_wait_for_futures_cancels_pending_work_after_first_failure(self) -> None:
        failed = Future()
        pending = Future()
        failed.set_exception(RuntimeError('boom'))

        with self.assertRaisesRegex(RuntimeError, 'boom'):
            _wait_for_futures([failed, pending])

        self.assertTrue(pending.cancelled())

    def test_live_run_stops_scheduler_after_normal_completion(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=2), cases=[])
            scheduler_refs: list[_SchedulerStub] = []
            thread_refs: list[_ThreadStub] = []

            def _scheduler_factory(**kwargs):
                scheduler = _SchedulerStub()
                scheduler_refs.append(scheduler)
                return scheduler

            def _thread_factory(*args, **kwargs):
                thread = _ThreadStub(*args, **kwargs)
                thread_refs.append(thread)
                return thread

            with patch('fuzzmeter.run.runner.SnapshotScheduler', side_effect=_scheduler_factory), \
                 patch('fuzzmeter.run.runner.threading.Thread', side_effect=_thread_factory), \
                 patch('fuzzmeter.run.runner.ThreadPoolExecutor', _ExecutorStub):
                result = _run_live_experiment(
                    db_path=run_dir / 'state.db',
                    campaign_config=config,
                    run_dir=run_dir,
                    run_id='run',
                    docker_runtime=None,
                    trial_configs=[_trial_config(run_dir)],
                    stop_event=threading.Event(),
                )

            self.assertEqual(run_dir, result)
            self.assertEqual(1, len(scheduler_refs))
            self.assertEqual(1, scheduler_refs[0].stop_calls)
            self.assertEqual(1, len(thread_refs))
            self.assertTrue(thread_refs[0].started)
            self.assertTrue(thread_refs[0].joined)

    def test_live_run_stops_after_snapshot_processing_failure(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            config = CampaignConfig(settings=CampaignSettings(parallel_jobs=2), cases=[])
            scheduler = _SchedulerStub()
            scheduler.failure = RuntimeError('coverage merge failed')
            stop_event = threading.Event()

            with patch('fuzzmeter.run.runner.SnapshotScheduler', return_value=scheduler), \
                 patch('fuzzmeter.run.runner.run_one_trial'), \
                 patch('fuzzmeter.run.runner.cleanup_containers') as cleanup, \
                 self.assertRaisesRegex(SnapshotProcessingError, 'coverage merge failed'):
                _run_live_experiment(
                    db_path=run_dir / 'state.db',
                    campaign_config=config,
                    run_dir=run_dir,
                    run_id='run',
                    docker_runtime=Mock(),
                    trial_configs=[_trial_config(run_dir)],
                    stop_event=stop_event,
                )

        self.assertTrue(stop_event.is_set())
        self.assertEqual(1, scheduler.stop_calls)
        cleanup.assert_called_once()

    def test_trial_records_snapshot_failure_and_stops_container(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            with DB.open(db_path) as db:
                ensure_schema(db)
                db.exec(
                    'INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)',
                    ('run', 1, 'config'),
                )
            config = _trial_config(root)
            layout = TrialLayout.from_config(trial_dir=root / 'trial', cfg=config)
            layout.fuzzer_log.parent.mkdir(parents=True)
            input_corpus = root / 'input'
            input_corpus.mkdir()
            scheduler = Mock()
            scheduler.raise_if_failed.side_effect = SnapshotProcessingError('coverage failed')
            container = Mock()
            container.start.return_value = True

            with patch(
                'fuzzmeter.trial.runner.prepare_live_workspace',
                return_value=(layout, input_corpus),
            ), patch('fuzzmeter.trial.runner.TrialContainer', return_value=container), \
                 patch('fuzzmeter.trial.runner.subprocess.Popen', return_value=Mock()), \
                 self.assertRaisesRegex(SnapshotProcessingError, 'coverage failed'):
                run_one_trial(
                    docker_runtime=Mock(fuzzer_dirs={}),
                    db_path=db_path,
                    run_id='run',
                    run_dir=root,
                    config=config,
                    scheduler=scheduler,
                    stop_event=threading.Event(),
                )

            with DB.open(db_path) as db:
                status = db.scalar('SELECT status FROM trials')

        self.assertEqual('failed_measurement', status)
        container.stop.assert_called_once()
        scheduler.unregister.assert_called_once_with(config.trial_key, completed=False)

    def test_trial_fails_alone_when_its_fuzzer_exits_early(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            with DB.open(db_path) as db:
                ensure_schema(db)
                db.exec(
                    'INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)',
                    ('run', 1, 'config'),
                )
            config = _trial_config(root)
            layout = TrialLayout.from_config(trial_dir=root / 'trial', cfg=config)
            layout.fuzzer_log.parent.mkdir(parents=True)
            input_corpus = root / 'input'
            input_corpus.mkdir()
            scheduler = Mock()
            container = Mock()
            container.start.return_value = True
            container.monitor_until_deadline.side_effect = PrematureExitError('exit_code=137')

            with patch(
                'fuzzmeter.trial.runner.prepare_live_workspace',
                return_value=(layout, input_corpus),
            ), patch('fuzzmeter.trial.runner.TrialContainer', return_value=container), \
                 patch('fuzzmeter.trial.runner.subprocess.Popen', return_value=Mock()):
                run_one_trial(
                    docker_runtime=Mock(fuzzer_dirs={}),
                    db_path=db_path,
                    run_id='run',
                    run_dir=root,
                    config=config,
                    scheduler=scheduler,
                    stop_event=threading.Event(),
                )

            with DB.open(db_path) as db:
                status = db.scalar('SELECT status FROM trials')

        self.assertEqual('failed_runtime', status)
        container.stop.assert_called_once()
        scheduler.unregister.assert_called_once_with(config.trial_key, completed=False)

    def test_final_wave_measures_on_the_cpus_of_the_finished_trials(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            first = _create_trial_instance(root=root, db_path=db_path, start_ts=100, rep_idx=0)
            second = _create_trial_instance(root=root, db_path=db_path, start_ts=100, rep_idx=1)
            scheduler = SnapshotScheduler(
                db_path=db_path,
                run_dir=root,
                run_id='run',
                campaign_seconds=300,
                every_seconds=60,
                docker_runtime=DockerRuntime(fuzzer_dirs={}, out_src=str(root), run_user='1000:1000',
                                             run_id='run', memory=None, memory_swap=None, measurement_cpus='0,5'),
                jobs=1,
                parallel_jobs=3,
                total_trials=2,
                trial_workers=2,
            )
            item = SnapshotData(tick_idx=1, end_ts=160, render_heavy=False, trials=(second,),
                                campaign_trials=(first, second))
            measured_with = []

            def _collect(**kwargs):
                measured_with.append((kwargs['jobs'], kwargs['docker_runtime'].measurement_cpus))
                return []

            db = DB.open(db_path)
            try:
                with patch('fuzzmeter.snapshot.scheduler.collect_snapshots', side_effect=_collect):
                    scheduler.register(first, cpus='1')
                    scheduler._process_tick(db=db, items=[item], replay_mode=False)
                    scheduler.register(second, cpus='2')
                    scheduler._process_tick(db=db, items=[item], replay_mode=False)
                    scheduler.unregister(first.config.trial_key, completed=True)
                    scheduler._process_tick(db=db, items=[item], replay_mode=False)
            finally:
                db.close()

        # A slot freed before the last trial starts goes to a later trial, so only the last wave
        # hands the CPUs of its finished trials to the measurement, together with their jobs.
        self.assertEqual([(1, '0,5'), (1, '0,5'), (2, '0,5,1')], measured_with)

    def test_process_tick_creates_tick_snapshot_and_runs_snapshot_work(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            trial = _create_trial_instance(root=root, db_path=db_path, start_ts=100)
            _write_output(trial.layout.corpus_dirs[0] / 'id:000001', 'corpus', mtime_s=110)
            _write_output(trial.layout.crashes_dirs[0] / 'id:000002', 'crash', mtime_s=120)
            finalized = []

            def on_finalized(finished):
                with DB.open(db_path) as check_db:
                    self.assertEqual('completed', db_snapshot.list_ticks(check_db, run_id='run')[0]['status'])
                finalized.append(finished)

            scheduler = SnapshotScheduler(
                db_path=db_path,
                run_dir=root,
                run_id='run',
                campaign_seconds=300,
                every_seconds=60,
                docker_runtime=None,
                jobs=2,
                on_trial_finalized=on_finalized,
            )
            snapshot = TrialCoverageSnapshot(
                trial=trial,
                snapshot_id=1,
                snapshot_dir=trial.layout.snapshots_dir / 'snap_000001',
                tick_idx=1,
            )

            db = DB.open(db_path)
            try:
                db_snapshot.insert_tick(db, run_id='run', idx=1, ts=130)
                with patch(
                    'fuzzmeter.snapshot.scheduler.collect_snapshots',
                    return_value=[snapshot],
                ) as collect, \
                     patch('fuzzmeter.snapshot.scheduler.process_snapshot_coverage') as process_coverage:
                    scheduler._process_tick(
                        db=db,
                        items=[SnapshotData(
                            tick_idx=1,
                            end_ts=130,
                            render_heavy=True,
                            trials=(trial,),
                            campaign_trials=(trial,),
                            final_trials=(trial,),
                        )],
                        replay_mode=False,
                    )
                tick = db_snapshot.list_ticks(db, run_id='run')[0]
            finally:
                db.close()

            collect.assert_called_once()
            self.assertEqual([(trial, 1, 130)], collect.call_args.kwargs['due'])
            self.assertEqual(False, collect.call_args.kwargs['replay_mode'])
            process_coverage.assert_called_once()
            self.assertEqual([snapshot], process_coverage.call_args.kwargs['snapshots'])
            self.assertEqual((trial,), process_coverage.call_args.kwargs['campaign_trials'])
            self.assertEqual('completed', tick['status'])
            self.assertIsNone(tick['error'])
            self.assertEqual([trial], finalized)

    def test_failed_final_coverage_does_not_release_trial(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            db_path = root / 'state.db'
            trial = _create_trial_instance(root=root, db_path=db_path, start_ts=100)
            finalized = []
            scheduler = SnapshotScheduler(
                db_path=db_path, run_dir=root, run_id='run', campaign_seconds=300,
                every_seconds=60, docker_runtime=None, on_trial_finalized=finalized.append,
            )
            with DB.open(db_path) as db:
                db_snapshot.insert_tick(db, run_id='run', idx=1, ts=130)
                db.commit()
                with patch('fuzzmeter.snapshot.scheduler.collect_snapshots', return_value=[]), \
                     patch('fuzzmeter.snapshot.scheduler.process_snapshot_coverage',
                           side_effect=RuntimeError('coverage failed')), \
                     self.assertRaisesRegex(RuntimeError, 'coverage failed'):
                    scheduler._process_tick(
                        db=db,
                        items=[SnapshotData(1, 130, True, (trial,), (trial,), (trial,))],
                        replay_mode=False,
                    )
            self.assertEqual([], finalized)

    def test_collector_parallelizes_trial_snapshot_collection(self) -> None:
        seen_threads: set[int] = set()
        barrier = threading.Barrier(2)
        trials = [_bare_trial_instance(db_id=idx, root=Path('/tmp'), start_ts=100, rep_idx=idx) for idx in (1, 2, 3)]

        def _collect_trial_input_files(**kwargs):
            seen_threads.add(threading.get_ident())
            try:
                barrier.wait(timeout=2)
            except threading.BrokenBarrierError:
                pass
            trial = kwargs['trial']
            return trial, trial.layout.snapshots_dir / 'snap_000001', None, {'corpus': [], 'crashes': []}

        with patch(
            'fuzzmeter.snapshot.collector._collect_trial_input_files',
            side_effect=_collect_trial_input_files,
        ), patch(
            'fuzzmeter.snapshot.collector.repro_ingest.prepare_input_sets',
            return_value=[[], [], [], [], [], []],
        ), patch(
            'fuzzmeter.snapshot.collector._save_trial_snapshot',
            return_value=None,
        ):
            snapshots = collect_snapshots(
                db_path=Path('/tmp/unused.db'),
                run_id='run',
                docker_runtime=None,
                due=[(trial, 1, 200) for trial in trials],
                replay_mode=False,
                jobs=2,
            )

        self.assertEqual([], snapshots)
        self.assertGreaterEqual(len(seen_threads), 2)

    def test_collector_accepts_tick_without_active_trials(self) -> None:
        snapshots = collect_snapshots(
            db_path=Path('/tmp/unused.db'),
            run_id='run',
            docker_runtime=None,
            due=[],
            replay_mode=True,
            jobs=2,
        )

        self.assertEqual([], snapshots)

    def test_tick_worker_records_processing_failure(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            db = DB.open(db_path)
            try:
                ensure_schema(db)
                db.exec('INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)', ('run', 1, 'config'))
                db_snapshot.insert_tick(db, run_id='run', idx=1, ts=100)
                db.commit()
            finally:
                db.close()

            stop_event = threading.Event()
            scheduler = SnapshotScheduler(
                db_path=db_path,
                run_dir=root,
                run_id='run',
                campaign_seconds=300,
                every_seconds=60,
                docker_runtime=None,
                stop_event=stop_event,
            )
            scheduler._schedule_tick(
                tick_idx=1,
                ts=100,
                render_heavy=False,
                trials=(),
                campaign_trials=(),
            )
            scheduler._tick_queue.put(None)

            with patch.object(scheduler, '_process_tick', side_effect=RuntimeError('coverage exploded')):
                scheduler._tick_worker_loop()

            db = DB.open(db_path)
            try:
                tick = db_snapshot.list_ticks(db, run_id='run')[0]
            finally:
                db.close()

        self.assertEqual('failed', tick['status'])
        self.assertIn('coverage exploded', tick['error'])
        self.assertTrue(stop_event.is_set())
        with self.assertRaisesRegex(SnapshotProcessingError, 'coverage exploded'):
            scheduler.raise_if_failed()

    def test_tick_worker_records_shutdown_interruption_as_aborted(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            db = DB.open(db_path)
            try:
                ensure_schema(db)
                db.exec('INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)', ('run', 1, 'config'))
                db_snapshot.insert_tick(db, run_id='run', idx=1, ts=100)
                db.commit()
            finally:
                db.close()

            # The signal handler sets the shared stop event before it sweeps the
            # containers, so a tick killed by that sweep must not be reported as
            # a measurement failure.
            stop_event = threading.Event()
            stop_event.set()
            scheduler = SnapshotScheduler(
                db_path=db_path,
                run_dir=root,
                run_id='run',
                campaign_seconds=300,
                every_seconds=60,
                docker_runtime=None,
                stop_event=stop_event,
            )
            scheduler._schedule_tick(
                tick_idx=1,
                ts=100,
                render_heavy=False,
                trials=(),
                campaign_trials=(),
            )
            scheduler._tick_queue.put(None)

            with patch.object(scheduler, '_process_tick', side_effect=RuntimeError('container removed')):
                scheduler._tick_worker_loop()

            db = DB.open(db_path)
            try:
                tick = db_snapshot.list_ticks(db, run_id='run')[0]
            finally:
                db.close()

        self.assertEqual('aborted', tick['status'])
        self.assertIn('container removed', tick['error'])

    def test_tick_worker_measures_queued_ticks_together_but_a_trial_once_per_pass(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            first = _bare_trial_instance(db_id=1, root=root, start_ts=100, rep_idx=0)
            second = _bare_trial_instance(db_id=2, root=root, start_ts=110, rep_idx=1)
            scheduler = SnapshotScheduler(
                db_path=root / 'state.db',
                run_dir=root,
                run_id='run',
                campaign_seconds=300,
                every_seconds=60,
                docker_runtime=None,
            )
            for tick_idx, ts, trial in ((1, 160, first), (2, 170, second), (3, 220, first), (4, 230, second)):
                scheduler._schedule_tick(
                    tick_idx=tick_idx,
                    ts=ts,
                    render_heavy=False,
                    trials=(trial,),
                    campaign_trials=(first, second),
                )
            scheduler._tick_queue.put(None)
            passes: list[list[tuple[int, int]]] = []

            def _capture_pass(**kwargs):
                passes.append([(item.tick_idx, item.end_ts) for item in kwargs['items']])

            with patch.object(scheduler, '_process_tick', side_effect=_capture_pass):
                scheduler._tick_worker_loop()

        self.assertEqual([[(1, 160), (2, 170)], [(3, 220), (4, 230)]], passes)

    def test_replay_scheduler_creates_periodic_and_last_ticks_from_replay_time(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            trial = _create_trial_instance(root=root, db_path=db_path, start_ts=100, end_ts=220)
            _write_output(trial.layout.corpus_dirs[0] / 'id:000001', 'first', mtime_s=110)
            _write_output(trial.layout.corpus_dirs[0] / 'id:000002', 'last', mtime_s=210)
            (trial.layout.trial_dir / 'replay_timeline.json').write_text(
                (
                    '{"start_ts":100,"end_ts":220,'
                    '"file_times_ns":{"default/queue/id:000001":110000000000,'
                    '"default/queue/id:000002":210000000000}}'
                ),
                encoding='utf-8',
            )

            scheduler = ReplaySnapshotScheduler(
                db_path=db_path,
                run_dir=root,
                run_id='run',
                campaign_seconds=120,
                every_seconds=50,
                docker_runtime=None,
                jobs=2,
            )
            scheduler.register(trial)

            with patch('fuzzmeter.snapshot.collector._read_stats', return_value={}), \
                 patch('fuzzmeter.snapshot.scheduler.process_snapshot_coverage'):
                scheduler.run_loop()

            db = DB.open(db_path)
            try:
                ticks = db_snapshot.list_ticks(db, run_id='run')
                snapshots = db_snapshot.list_trial_snapshots(db, trial_row_id=trial.db_id)
            finally:
                db.close()

            self.assertEqual([150, 200, 220], [row['ts'] for row in ticks])
            self.assertEqual([1, 2, 3], [row['idx'] for row in ticks])
            self.assertEqual([1, 2, 3], [row['idx'] for row in snapshots])
            self.assertEqual(2, snapshots[-1]['corpus_files'])
            self.assertTrue((trial.layout.snapshots_dir / 'snap_000003' / 'corpus' / 'id:000002').is_file())


    def test_replay_scheduler_measures_the_same_period_of_every_trial_together(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'state.db'
            trials = []
            # The second trial starts after the first one ended, like one of a later wave.
            for rep_idx, start_ts in enumerate((100, 300)):
                trial = _create_trial_instance(
                    root=root, db_path=db_path, start_ts=start_ts, end_ts=start_ts + 120, rep_idx=rep_idx,
                )
                (trial.layout.trial_dir / 'replay_timeline.json').write_text(
                    f'{{"start_ts":{start_ts},"end_ts":{start_ts + 120},"file_times_ns":{{}}}}',
                    encoding='utf-8',
                )
                trials.append(trial)

            scheduler = ReplaySnapshotScheduler(
                db_path=db_path,
                run_dir=root,
                run_id='run',
                campaign_seconds=120,
                every_seconds=50,
                docker_runtime=None,
                jobs=2,
            )
            for trial in trials:
                scheduler.register(trial)
            passes: list[list[tuple[int, bool]]] = []
            process_tick = scheduler._process_tick

            def _record_pass(**kwargs):
                passes.append([(item.end_ts, item.render_heavy) for item in kwargs['items']])
                process_tick(**kwargs)

            with patch.object(scheduler, '_process_tick', side_effect=_record_pass), \
                 patch('fuzzmeter.snapshot.collector._read_stats', return_value={}), \
                 patch('fuzzmeter.snapshot.scheduler.process_snapshot_coverage'):
                scheduler.run_loop()

            db = DB.open(db_path)
            try:
                snapshot_times = [
                    [row['ts'] for row in db_snapshot.list_trial_snapshots(db, trial_row_id=trial.db_id)]
                    for trial in trials
                ]
            finally:
                db.close()

        self.assertEqual([[150, 200, 220], [350, 400, 420]], snapshot_times)
        self.assertEqual(
            [[(150, False), (350, False)], [(200, False), (400, False)], [(220, True), (420, True)]],
            passes,
        )

if __name__ == '__main__':
    unittest.main()
