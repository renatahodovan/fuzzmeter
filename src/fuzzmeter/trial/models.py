# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Describe trial configuration, filesystem layout, and concrete run instances.'''

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from ..config.models import CampaignCase, FuzzTarget
from ..fuzzers import OutputPaths

FUZZ_DIR = Path('work')
SNAPSHOTS_DIR = Path('snapshots')
LOGS_DIR = Path('logs')
FUZZER_LOG = Path('logs/fuzzer.log')
DICTIONARY_FILE = Path('dictionary.dict')


@dataclass(frozen=True)
class TrialConfig:
    '''Describe one logical trial independent of its run directory.'''

    case: CampaignCase
    fuzz_target_bin: Path
    rep_idx: int
    trial_key: str
    output_paths: OutputPaths
    trial_timeout: int
    snapshot_preprocess: Path | None
    dictionary: Path | None

    @property
    def fuzz_target(self) -> FuzzTarget:
        return self.case.fuzz_target


@dataclass(frozen=True)
class ReplayTrialConfig(TrialConfig):
    '''Describe a trial that replays a recorded fuzzing directory instead of fuzzing.'''

    replay_dir: Path


@dataclass(frozen=True)
class TrialLayout:
    '''Describe host-side paths for one concrete trial.'''

    trial_dir: Path
    fuzz_dir: Path
    corpus_dirs: tuple[Path, ...]
    crashes_dirs: tuple[Path, ...]
    hangs_dirs: tuple[Path, ...]
    snapshots_dir: Path
    logs_dir: Path
    fuzzer_log: Path

    @classmethod
    def from_config(cls, *, trial_dir: Path, cfg: TrialConfig) -> TrialLayout:
        '''Resolve the host-side filesystem layout for one trial config.'''
        fuzz_dir = trial_dir / FUZZ_DIR
        return cls(
            trial_dir=trial_dir,
            fuzz_dir=fuzz_dir,
            corpus_dirs=tuple(fuzz_dir / root for root in cfg.output_paths.corpus_roots),
            crashes_dirs=tuple(fuzz_dir / root for root in cfg.output_paths.crashes_roots),
            hangs_dirs=tuple(fuzz_dir / root for root in cfg.output_paths.hangs_roots),
            snapshots_dir=trial_dir / SNAPSHOTS_DIR,
            logs_dir=trial_dir / LOGS_DIR,
            fuzzer_log=trial_dir / FUZZER_LOG,
        )


@dataclass(frozen=True)
class TrialInstance:
    '''Bind a trial config and layout to one concrete database/run instance.'''

    db_id: int
    config: TrialConfig
    layout: TrialLayout
    container_name: str
    fuzzer_dirs: dict[str, Path]
    start_ts: int


@dataclass(frozen=True)
class ReplayTrialInstance(TrialInstance):
    '''Extend a trial instance with the fixed replay end timestamp.'''

    end_ts: int
