# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Prepare replay trials from previously recorded fuzzer outputs.'''

from __future__ import annotations

import json
import logging
import shutil

from pathlib import Path

from ..db import open_db
from ..db import trials as db_trials
from ..docker import DockerRuntime
from .models import FUZZ_DIR, FUZZER_LOG, ReplayTrialConfig, ReplayTrialInstance
from .workspace import prepare_replay_workspace

LOG = logging.getLogger(__name__)


def prepare_replay_trial(
    *,
    db_path: Path,
    docker_runtime: DockerRuntime,
    run_dir: Path,
    run_id: str,
    cfg: ReplayTrialConfig,
    source_dir: Path | None = None,
) -> ReplayTrialInstance:
    '''Prepare one replay trial workspace and detect its replay time range.'''
    source_dir = source_dir if source_dir is not None else cfg.replay_dir
    layout = prepare_replay_workspace(run_dir=run_dir, cfg=cfg)
    LOG.info('Linking replay source from %s to %s', cfg.replay_dir, layout.fuzz_dir)
    layout.fuzz_dir.symlink_to(source_dir, target_is_directory=True)
    # Some fuzzers report their statistics only in their log, which a FuzzMeter trial keeps
    # beside the directory it fuzzed in.
    recorded_log = cfg.replay_dir.parent / FUZZER_LOG
    if cfg.replay_dir.name in (FUZZ_DIR.name, 'fuzz') and recorded_log.is_file():
        shutil.copyfile(recorded_log, layout.fuzzer_log)

    replay_start_ns = source_dir.stat().st_mtime_ns
    for corpus_root in cfg.output_paths.corpus_roots:
        if not (source_dir / corpus_root).is_dir():
            raise RuntimeError(f'Replay trial path must contain the corpus root {corpus_root}: {cfg.replay_dir}')

    file_times_ns: dict[str, int] = {}
    for output_root in (*cfg.output_paths.corpus_roots, *cfg.output_paths.crashes_roots):
        root = source_dir / output_root
        if not root.is_dir():
            continue
        for path in root.rglob('*'):
            if not path.is_file():
                continue

            rel_path = path.relative_to(source_dir)
            if any(part.startswith('.') for part in rel_path.parts):
                continue

            file_times_ns[str(rel_path).replace('\\', '/')] = max(path.stat().st_mtime_ns, replay_start_ns)

    start_ts = replay_start_ns // 1_000_000_000
    # The trial ran for the configured time even if it saved nothing towards its end, or
    # nothing but its seeds; outputs recorded beyond that time are replayed as well.
    end_ts = max(max(file_times_ns.values(), default=0) // 1_000_000_000, start_ts + cfg.trial_timeout)
    (layout.trial_dir / 'replay_timeline.json').write_text(
        json.dumps(
            {
                'start_ts': start_ts,
                'end_ts': end_ts,
                'file_times_ns': dict(sorted(file_times_ns.items())),
            },
            indent=2,
            sort_keys=True,
        ),
        encoding='utf-8',
    )

    with open_db(db_path) as db:
        trial_db_id = db_trials.ensure_trial_row(
            db,
            run_id=run_id,
            started_ts=start_ts,
            record=db_trials.TrialRecord(
                fuzzer=cfg.case.fuzzer.id,
                benchmark=cfg.fuzz_target.benchmark.name,
                fuzz_target=cfg.fuzz_target.fuzz_target,
                rep=cfg.rep_idx,
                time_seconds=cfg.trial_timeout,
                status='running',
                fuzzer_image=cfg.case.images.runner,
                build_config_json=json.dumps(cfg.case.build_config, sort_keys=True),
                runtime_config_json=json.dumps(cfg.case.run_config, sort_keys=True),
            ),
        )

    return ReplayTrialInstance(
        db_id=trial_db_id,
        config=cfg,
        layout=layout,
        container_name=f'replay-{cfg.trial_key}',
        fuzzer_dirs=docker_runtime.fuzzer_dirs,
        start_ts=start_ts,
        end_ts=end_ts,
    )
