# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Run live and replay fuzzing experiments and coordinate trial execution.'''

from __future__ import annotations

import logging
import os
import queue
import subprocess
import threading
import time
import uuid

from concurrent.futures import Future, ThreadPoolExecutor, as_completed
from contextlib import ExitStack
from dataclasses import replace
from pathlib import Path
from typing import TypeVar

from ..artifacts.builder import prepare_artifacts
from ..config import CampaignConfig
from ..db import ensure_schema, open_db
from ..db import runs as db_runs
from ..db import trials as db_trials
from ..docker import DockerRuntime
from ..reporting import write_report
from ..snapshot import ReplaySnapshotScheduler, SnapshotScheduler
from ..trial.builder import plan_trials
from ..trial.models import ReplayTrialConfig, TrialConfig
from ..trial.replay import prepare_replay_trial
from ..trial.runner import run_one_trial
from ..trial.tmpfs import archive_fuzz_dir, archived_fuzz_dir, preflight
from .cpus import physical_cores
from .lifecycle import RunLifecycle
from .shutdown import RunShutdown, cleanup_containers

LOG = logging.getLogger(__name__)

_T = TypeVar('_T')


def _live_resource_plan(*, total_jobs: int, snapshot_jobs: int | None = None) -> tuple[int, int]:
    if total_jobs == 1:
        return 1, 0

    if snapshot_jobs:
        if snapshot_jobs >= total_jobs:
            raise ValueError(
                f'Snapshot jobs must not exhaust all the available parallelism ({total_jobs} > {snapshot_jobs})'
            )
        return total_jobs - snapshot_jobs, snapshot_jobs

    if total_jobs == 2:
        trial_workers, snapshot_workers = 1, 1
    else:
        snapshot_workers = total_jobs // 3
        trial_workers = total_jobs - snapshot_workers

    return trial_workers, snapshot_workers


def _initialize_run_dir(
    *,
    run_dir: Path,
    run_id: str,
    db_path: Path,
    config_src: str,
    campaign_config: CampaignConfig,
    label: str | None = None,
    tmpfs_run_dir: Path | None = None,
) -> None:
    '''Initialize run metadata, config files, and database schema.'''
    (run_dir / 'config.yaml').write_text(config_src, encoding='utf-8')
    with open_db(db_path) as db:
        ensure_schema(db)
        db_runs.upsert_run(
            db,
            run_id=run_id,
            created_ts=int(time.time()),
            config_src=config_src,
            label=label,
            tmpfs_run_dir=str(tmpfs_run_dir) if tmpfs_run_dir is not None else None,
        )

    campaign_config.write_run_config(run_dir)


def run_experiment(
    campaign_config: CampaignConfig,
    out_root: Path,
    config_src: str,
    label: str | None = None,
    generate_static_report: bool = False,
) -> Path:
    '''Run a fuzzing or replay experiment and return the run directory.'''
    run_id = str(uuid.uuid4())
    docker_runtime = DockerRuntime(
        fuzzer_dirs=campaign_config.fuzzer_dirs,
        out_src=str(out_root),
        run_user=f'{os.getuid()}:{os.getgid()}',
        run_id=run_id,
        memory=campaign_config.settings.memory,
        memory_swap=campaign_config.settings.memory_swap
    )

    timestamp = time.strftime('%Y-%m-%d_%H%M%S', time.localtime())
    if label is not None:
        timestamp = f'{timestamp}-{label}'
    run_dir = Path(out_root) / timestamp
    if campaign_config.settings.tmpfs_workdir is not None:
        trial_workers, _ = _live_resource_plan(
            total_jobs=campaign_config.settings.parallel_jobs,
            snapshot_jobs=campaign_config.settings.snapshot_jobs,
        )
        docker_runtime = replace(docker_runtime, tmpfs_run_dir=preflight(
            Path(campaign_config.settings.tmpfs_workdir), run_dir, run_id,
            trial_workers, campaign_config.settings.memory,
        ))
    with RunShutdown(docker_runtime) as shutdown:
        run_dir.mkdir(parents=True)

        db_path = run_dir / 'fuzzmeter.db'
        _initialize_run_dir(run_dir=run_dir,
                            run_id=run_id,
                            db_path=db_path,
                            config_src=config_src,
                            campaign_config=campaign_config,
                            label=label,
                            tmpfs_run_dir=docker_runtime.tmpfs_run_dir)

        with RunLifecycle(db_path, run_id) as lifecycle:
            fuzz_binaries = prepare_artifacts(
                campaign_config=campaign_config,
                db_path=db_path,
                run_dir=run_dir,
                run_id=run_id,
                docker_runtime=docker_runtime,
            )
            trial_configs = plan_trials(campaign_config=campaign_config, fuzz_binaries=fuzz_binaries)
            replay_trial_configs = [cfg for cfg in trial_configs if isinstance(cfg, ReplayTrialConfig)]

            if replay_trial_configs:
                if len(replay_trial_configs) != len(trial_configs):
                    raise RuntimeError('Replay trials cannot be mixed with live fuzzing trials in the same run')
                lifecycle.phase('running', planned_trials=len(trial_configs),
                                trial_workers=campaign_config.settings.parallel_jobs, mode='replay',
                                snapshot_enabled=True,
                                snapshot_every_seconds=campaign_config.settings.snapshot_every_seconds,
                                time_seconds=campaign_config.settings.time_seconds)
                _run_replay_experiment(
                    db_path=db_path,
                    campaign_config=campaign_config,
                    run_dir=run_dir,
                    run_id=run_id,
                    docker_runtime=docker_runtime,
                    trial_configs=replay_trial_configs,
                )
            else:
                if not trial_configs:
                    raise RuntimeError('Does not found any valid experiment to run.')
                trial_workers, snap_jobs = _live_resource_plan(
                    total_jobs=campaign_config.settings.parallel_jobs,
                    snapshot_jobs=campaign_config.settings.snapshot_jobs,
                )
                lifecycle.phase('running', planned_trials=len(trial_configs),
                                trial_workers=trial_workers, mode='live', snapshot_enabled=snap_jobs > 0,
                                snapshot_every_seconds=campaign_config.settings.snapshot_every_seconds,
                                time_seconds=campaign_config.settings.time_seconds)
                _run_live_experiment(
                    db_path=db_path,
                    campaign_config=campaign_config,
                    run_dir=run_dir,
                    run_id=run_id,
                    docker_runtime=docker_runtime,
                    trial_configs=trial_configs,
                    stop_event=shutdown.stop_event,
                    lifecycle=lifecycle,
                )

            lifecycle.phase('finalizing')
            if generate_static_report:
                try:
                    write_report(run_dir, out_dir=run_dir / 'report')
                except Exception as exc:
                    lifecycle.report_failed(f'{type(exc).__name__}: {exc}')
                    raise
        return run_dir


def _run_live_experiment(
    *,
    db_path: Path,
    campaign_config: CampaignConfig,
    run_dir: Path,
    run_id: str,
    docker_runtime: DockerRuntime,
    trial_configs: list[TrialConfig],
    stop_event: threading.Event,
    lifecycle: RunLifecycle | None = None,
) -> Path:
    trial_workers, snap_jobs = _live_resource_plan(
        total_jobs=campaign_config.settings.parallel_jobs,
        snapshot_jobs=campaign_config.settings.snapshot_jobs,
    )
    trial_cpus: list[str | None] = [None] * trial_workers
    cpus_per_trial = campaign_config.settings.cpus_per_trial
    if cpus_per_trial:
        # A trial gets the first logical CPU of each of its physical cores, so no other trial
        # shares them through their hyperthreads, and only as many trials run as there are cores.
        # The measurement gets the first cores, one for each snapshot job, with all their
        # hyperthreads, so that it neither slows the trials down nor waits for them. Once the last
        # trial has started, the scheduler adds the cores of the finished trials to these.
        cores = physical_cores()
        if snap_jobs:
            measurement_cores, cores = cores[:snap_jobs], cores[snap_jobs:]
            docker_runtime = replace(
                docker_runtime,
                measurement_cpus=','.join(str(cpu) for core in measurement_cores for cpu in core),
            )
            LOG.info('Measuring on CPUs %s', docker_runtime.measurement_cpus)
        trial_workers = min(trial_workers, len(cores) // cpus_per_trial)
        if not trial_workers:
            raise ValueError(f'The host has {len(cores)} physical cores, fewer than run.cpus_per_trial={cpus_per_trial}')
        trial_cpus = [
            ','.join(str(core[0]) for core in cores[slot * cpus_per_trial:(slot + 1) * cpus_per_trial])
            for slot in range(trial_workers)
        ]
    if lifecycle is not None:
        lifecycle.phase('running', trial_workers=trial_workers)
    free_trial_cpus: queue.SimpleQueue[str | None] = queue.SimpleQueue()
    for cpus in trial_cpus:
        free_trial_cpus.put(cpus)
    LOG.info(
        'Using trial_workers=%s snapshot_jobs=%s (parallel_jobs=%s)',
        trial_workers,
        snap_jobs,
        campaign_config.settings.parallel_jobs,
    )
    scheduler = None
    scheduler_thread = None
    archive_executor = None
    if snap_jobs == 0:
        LOG.warning('Snapshot collection is disabled because parallel_jobs=1; only fuzzing trials will run')
    else:
        if docker_runtime is not None and docker_runtime.tmpfs_run_dir is not None:
            archive_executor = ThreadPoolExecutor(max_workers=snap_jobs, thread_name_prefix='tmpfs-archive')

        def archive_completed_trial(trial):
            assert archive_executor is not None
            archive_executor.submit(archive_fuzz_dir, trial.layout.fuzz_dir, docker_runtime.measurement_cpus)

        scheduler = SnapshotScheduler(
            db_path=db_path,
            run_dir=run_dir,
            run_id=run_id,
            campaign_seconds=campaign_config.settings.time_seconds,
            every_seconds=campaign_config.settings.snapshot_every_seconds,
            coverage_export_every=campaign_config.settings.snapshot_export_every_ticks,
            docker_runtime=docker_runtime,
            jobs=snap_jobs,
            parallel_jobs=campaign_config.settings.parallel_jobs,
            total_trials=len(trial_configs),
            trial_workers=trial_workers,
            stop_event=stop_event,
            on_trial_finalized=archive_completed_trial if archive_executor is not None else None,
        )
        scheduler_thread = threading.Thread(target=scheduler.run_loop, name='snapshot-scheduler')
    executor: ThreadPoolExecutor | None = None
    futures: list[Future[None]] = []
    interrupted = False

    def run_trial_on_free_cpus(cfg: TrialConfig) -> None:
        # Every worker of the pool holds one set of CPUs while its trial runs.
        cpus = free_trial_cpus.get()
        try:
            run_one_trial(
                docker_runtime=docker_runtime,
                db_path=db_path,
                run_dir=run_dir,
                run_id=run_id,
                config=cfg,
                scheduler=scheduler,
                stop_event=stop_event,
                cpus=cpus,
            )
        finally:
            free_trial_cpus.put(cpus)

    LOG.info('Planned trials: %d', len(trial_configs))
    if len(trial_configs) > trial_workers:
        # The trials are planned repetition by repetition, so a wave holds whole repetitions of
        # every fuzzer-target pair if the slots are a multiple of the pairs, and a last wave
        # that is not full runs its trials beside fewer others, which makes them faster.
        waves = -(-len(trial_configs) // trial_workers)
        last_wave = len(trial_configs) - (waves - 1) * trial_workers
        cases = len(campaign_config.cases)
        LOG.warning(
            'The %d trials run in %d waves of %d slots%s',
            len(trial_configs),
            waves,
            trial_workers,
            '' if last_wave == trial_workers else (
                f'; the last wave runs only {last_wave} trials, beside fewer others than the rest'
                + (f', {trial_workers // cases} repetitions of the {cases} fuzzer-target pairs fill a wave'
                   if 0 < cases <= trial_workers else '')
            ),
        )

    if scheduler_thread is not None:
        scheduler_thread.start()
    try:
        executor = ThreadPoolExecutor(max_workers=trial_workers)
        futures = [executor.submit(run_trial_on_free_cpus, cfg) for cfg in trial_configs]
        _wait_for_futures(futures)
        if scheduler is not None:
            scheduler.raise_if_failed()
    except (KeyboardInterrupt, SystemExit):
        interrupted = True
        LOG.warning('Interrupt received, stopping active trial containers...')
        for future in futures:
            future.cancel()
        raise
    except Exception as exc:
        interrupted = True
        LOG.error('Failure during fuzzing: %s', exc)
        raise
    finally:
        if interrupted:
            try:
                # Order matters: the scheduler has to know it is stopping before
                # the sweep removes the containers under its in-flight tick, or
                # the resulting error is recorded as a measurement failure.
                stop_event.set()
                if scheduler is not None:
                    scheduler.stop()
                cleanup_containers(docker_runtime)
            except Exception as exc:
                LOG.error('Failed to stop snapshot scheduler: %s', exc)
        if executor is not None:
            executor.shutdown(wait=True, cancel_futures=interrupted)
        if not interrupted and scheduler is not None:
            try:
                scheduler.stop()
            except Exception as exc:
                LOG.error('Failed to stop snapshot scheduler: %s', exc)
        if scheduler_thread is not None:
            scheduler_thread.join()
        if archive_executor is not None:
            archive_executor.shutdown(wait=True)
        if campaign_config.settings.tmpfs_workdir is not None:
            assert docker_runtime.tmpfs_run_dir is not None
            # Joining the scheduler and archive pool completes all final ticks and archives.
            cleanup_containers(docker_runtime)
            try:
                running = subprocess.run(
                    ['docker', 'ps', '-q', '--filter', f'label=fuzzmeter.run={run_id}'],
                    capture_output=True, text=True, check=True, timeout=30,
                ).stdout.strip()
                if running:
                    raise RuntimeError(f'Containers are still running: {running}')
            except Exception as exc:
                LOG.error('TMPFS DATA PRESERVED at %s: %s', docker_runtime.tmpfs_run_dir, exc)
                raise RuntimeError('Cannot safely archive while container state is unknown') from exc
            failed_archives = []
            for cfg in trial_configs:
                fuzz_dir = run_dir / 'trials' / cfg.trial_key / 'work'
                if fuzz_dir.is_symlink() and not archive_fuzz_dir(fuzz_dir, docker_runtime.measurement_cpus):
                    failed_archives.append(str(fuzz_dir))
            try:
                docker_runtime.tmpfs_run_dir.rmdir()
            except OSError:
                LOG.error('Preserved tmpfs run data at %s', docker_runtime.tmpfs_run_dir)
            if failed_archives:
                raise RuntimeError(f'Tmpfs archives failed: {failed_archives}; data remains at {docker_runtime.tmpfs_run_dir}')

    if scheduler is not None:
        try:
            scheduler.raise_if_failed()
        except Exception:
            cleanup_containers(docker_runtime)
            raise

    return run_dir


def _run_replay_experiment(
    *,
    db_path: Path,
    campaign_config: CampaignConfig,
    run_dir: Path,
    run_id: str,
    docker_runtime: DockerRuntime,
    trial_configs: list[ReplayTrialConfig],
) -> Path:
    with ExitStack() as extracted:
        if docker_runtime is not None and docker_runtime.tmpfs_run_dir is not None:
            extracted.callback(docker_runtime.tmpfs_run_dir.rmdir)
        sources = {}
        for cfg in trial_configs:
            if isinstance(cfg, ReplayTrialConfig) and not cfg.replay_dir.is_dir():
                tmp_root = docker_runtime.tmpfs_run_dir or run_dir / 'tmp'
                sources[cfg.trial_key] = {'source_dir': extracted.enter_context(
                    archived_fuzz_dir(cfg.replay_dir, tmp_root),
                )}
        prep_jobs = min(campaign_config.settings.parallel_jobs, len(trial_configs))
        # No fuzzing competes with replay measurement, so it gets the whole budget.
        snap_jobs = campaign_config.settings.parallel_jobs
        LOG.info('Using replay prep_workers=%s snap_jobs=%s', prep_jobs, snap_jobs)

        try:
            with ThreadPoolExecutor(max_workers=prep_jobs) as executor:
                futures = [
                    executor.submit(
                        prepare_replay_trial,
                        db_path=db_path,
                        docker_runtime=docker_runtime,
                        run_dir=run_dir,
                        run_id=run_id,
                        cfg=cfg,
                        **sources.get(cfg.trial_key, {}),
                    )
                    for cfg in trial_configs
                ]
                prepared_trials = _wait_for_futures(futures)

            if not prepared_trials:
                raise RuntimeError('Could not find any replayable artifacts.')
        except (KeyboardInterrupt, SystemExit):
            with open_db(db_path) as db:
                db_trials.set_running_trial_statuses(db, run_id=run_id, status='interrupted')
            raise
        except Exception:
            with open_db(db_path) as db:
                db_trials.set_running_trial_statuses(db, run_id=run_id, status='failed_replay')
            raise

        scheduler = ReplaySnapshotScheduler(
            db_path=db_path,
            run_dir=run_dir,
            run_id=run_id,
            campaign_seconds=max(trial.end_ts - trial.start_ts for trial in prepared_trials),
            every_seconds=campaign_config.settings.snapshot_every_seconds,
            coverage_export_every=campaign_config.settings.snapshot_export_every_ticks,
            docker_runtime=docker_runtime,
            jobs=snap_jobs,
        )

        for prepared in prepared_trials:
            scheduler.register(prepared)

        status: str = 'done'
        try:
            scheduler.run_loop()
        except (KeyboardInterrupt, SystemExit):
            scheduler.stop()
            status = 'interrupted'
            raise
        except Exception:
            status = 'failed_replay'
            raise
        finally:
            try:
                with open_db(db_path) as db:
                    for prepared in prepared_trials:
                        db_trials.set_trial_status(
                            db,
                            trial_id=prepared.db_id,
                            status=status,
                            ended_ts=prepared.end_ts,
                        )
            finally:
                for prepared in prepared_trials:
                    scheduler.unregister(prepared.config.trial_key)
                cleanup_containers(docker_runtime)

        return run_dir


def _wait_for_futures(futures: list[Future[_T]]) -> list[_T]:
    results: list[_T] = []
    for future in as_completed(futures):
        try:
            results.append(future.result())
        except Exception as exc:
            for pending in futures:
                if pending is not future:
                    pending.cancel()
            raise exc

    return results
