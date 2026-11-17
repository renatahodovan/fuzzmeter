# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Run live fuzzing trials and coordinate their scheduler registration.'''

from __future__ import annotations

import json
import logging
import subprocess
import threading
import time

from pathlib import Path

from ..db import open_db
from ..db import trials as db_trials
from ..docker import DockerRuntime
from ..snapshot import SnapshotProcessingError, SnapshotScheduler
from .models import TrialConfig, TrialInstance
from .runtime import PrematureExitError, TrialContainer
from .workspace import prepare_live_workspace

LOG = logging.getLogger(__name__)


'''Run one live fuzzing trial in a prepared container workspace.'''
def run_one_trial(
    docker_runtime: DockerRuntime,
    db_path: Path,
    run_id: str,
    run_dir: Path,
    config: TrialConfig,
    scheduler: SnapshotScheduler | None,
    stop_event: threading.Event | None = None,
    cpus: str | None = None,
) -> None:
    LOG.info('Start fuzzing in %s%s', run_dir, f' on CPUs {cpus}' if cpus else '')
    workspace_options = {} if docker_runtime.tmpfs_run_dir is None else {'tmpfs_run_dir': docker_runtime.tmpfs_run_dir}
    layout, host_input_corpus_dir = prepare_live_workspace(run_dir=run_dir, cfg=config, **workspace_options)
    start_ts = int(time.time())

    with open_db(db_path) as db:
        trial_db_id = db_trials.ensure_trial_row(
            db,
            run_id=run_id,
            started_ts=start_ts,
            record=db_trials.TrialRecord(
                fuzzer=config.case.fuzzer.id,
                benchmark=config.fuzz_target.benchmark.name,
                fuzz_target=config.fuzz_target.fuzz_target,
                rep=config.rep_idx,
                time_seconds=config.trial_timeout,
                status='running',
                fuzzer_image=config.case.images.runner,
                build_config_json=json.dumps(config.case.build_config, sort_keys=True),
                runtime_config_json=json.dumps(config.case.run_config, sort_keys=True),
            ),
        )

    container_name = f'fm_{run_id}_{trial_db_id}_{config.trial_key}'
    trial_container = TrialContainer(
        docker_runtime=docker_runtime,
        container_name=container_name,
        config=config,
        run_dir=run_dir,
        input_corpus_dir=host_input_corpus_dir,
        fuzzer_log=layout.fuzzer_log,
        start_ts=start_ts,
        cpus=cpus,
    )
    trial = TrialInstance(
        db_id=trial_db_id,
        config=config,
        layout=layout,
        container_name=container_name,
        fuzzer_dirs=docker_runtime.fuzzer_dirs,
        start_ts=start_ts,
    )
    log_proc: subprocess.Popen[str] | None = None
    if scheduler is not None:
        scheduler.register(trial, cpus=cpus)
    status: str | None = None
    started = False
    stopped = False
    try:
        started = trial_container.start(stop_event=stop_event)
        if not started:
            status = 'interrupted'
            return
        with layout.fuzzer_log.open('a', encoding='utf-8', errors='replace') as log_file:
            log_proc = subprocess.Popen(
                ['docker', 'logs', '-f', container_name],
                stdout=log_file,
                stderr=subprocess.STDOUT,
                text=True,
                start_new_session=True,
            )
            trial_container.monitor_until_deadline(stop_event=stop_event)
            if scheduler is not None:
                scheduler.raise_if_failed()
    except SnapshotProcessingError:
        status = 'failed_measurement'
        LOG.error('Stopped trial %s after a snapshot measurement failure', config.trial_key)
        raise
    except PrematureExitError as exc:
        # A fuzzer that stops early (it crashes or runs out of memory) fails its own trial only:
        # the snapshots taken so far stay, and the other trials of the run go on.
        status = 'failed_runtime'
        LOG.error('Trial %s failed: %s', config.trial_key, exc)
    except Exception:
        status = 'failed_runtime' if started else 'failed_start'
        LOG.error('Failed to execute fuzzer in %s directory.', run_dir)
        raise
    else:
        status = 'interrupted' if stop_event is not None and stop_event.is_set() else 'done'
    finally:
        try:
            if started:
                try:
                    trial_container.stop(log_proc=log_proc)
                    stopped = True
                except Exception as exc:
                    LOG.error('Failed to stop trial container for %s: %s', config.trial_key, exc)

            if status is not None:
                with open_db(db_path) as db:
                    db_trials.set_trial_status(db, trial_id=trial_db_id, status=status, ended_ts=int(time.time()))

        finally:
            if scheduler is not None:
                scheduler.unregister(config.trial_key, completed=status == 'done' and stopped)
