# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Collect per-tick snapshot inputs from live or replay trial outputs.'''

from __future__ import annotations

import concurrent.futures as cf
import dataclasses
import hashlib
import json
import logging
import os
import time

from collections.abc import Sequence
from pathlib import Path
from typing import Any

from ..db import DB, open_db
from ..db import snapshot as db_snapshot
from ..docker import DockerRuntime
from ..fuzzers import FuzzerLoader
from ..repro import ingest as repro_ingest
from ..trial.models import TrialInstance
from .trial_snapshot import TrialCoverageSnapshot, TrialCrashSnapshot

LOG = logging.getLogger(__name__)
CUSTOM_METRICS_WARN_BYTES = 1024 * 1024


def collect_snapshots(
    *,
    db_path: Path,
    run_id: str,
    docker_runtime: DockerRuntime,
    due: Sequence[tuple[TrialInstance, int, int]],
    replay_mode: bool,
    jobs: int,
) -> tuple[list[TrialCoverageSnapshot], list[TrialCrashSnapshot]]:
    '''Collect snapshot work for every due (trial, tick index, snapshot time) at once.'''
    LOG.debug('\tCollect snapshot data for ticks %s', sorted({tick_idx for _, tick_idx, _ in due}))
    if not due:
        return [], []

    trial_jobs = min(len(due), jobs)
    start_time = time.time()

    # Detect all trial inputs before assigning the shared preprocess budget.
    with cf.ThreadPoolExecutor(max_workers=trial_jobs) as executor:
        collection_futures = [
            executor.submit(
                _collect_trial_input_files,
                db_path=db_path,
                tick_idx=tick_idx,
                end_ts=end_ts,
                trial=trial,
                replay_mode=replay_mode,
            )
            for trial, tick_idx, end_ts in due
        ]
        collected = [future.result() for future in collection_futures]

    # Flatten corpus and crash inputs so they share one preprocess scheduler.
    snapshot_inputs = [
        repro_ingest.InputSet(
            snapshot_dir=snapshot_dir,
            input_dir=snapshot_dir / kind,
            input_files=tuple(input_files[kind]),
            snapshot_preprocess=trial.config.snapshot_preprocess,
            case=trial.config.case,
        )
        for trial, snapshot_dir, _, input_files in collected
        for kind in ('corpus', 'crashes')
    ]
    prepared_sets = repro_ingest.prepare_input_sets(
        docker_runtime=docker_runtime,
        input_sets=snapshot_inputs,
        jobs=jobs,
    )
    ready = []
    # Input sets are flattened as corpus/crashes pairs for each collected trial.
    for (
        (trial, snapshot_dir, previous_snapshot, detected_by_kind),
        corpus_files,
        crash_files,
    ) in zip(collected, prepared_sets[::2], prepared_sets[1::2], strict=True):
        processed_by_kind = {
            'corpus': corpus_files,
            'crashes': crash_files,
        }
        ready.append((trial, snapshot_dir, previous_snapshot, detected_by_kind, processed_by_kind))

    # Persist snapshots only after every trial's inputs have been prepared.
    with cf.ThreadPoolExecutor(max_workers=trial_jobs) as executor:
        finalize_futures = [
            executor.submit(
                _save_trial_snapshot,
                db_path=db_path,
                run_id=run_id,
                tick_idx=tick_idx,
                end_ts=end_ts,
                trial=trial,
                snapshot_dir=snapshot_dir,
                previous_snapshot=previous_snapshot,
                detected_by_kind=detected_by_kind,
                processed_by_kind=processed_by_kind,
            )
            for (trial, snapshot_dir, previous_snapshot, detected_by_kind, processed_by_kind), (_, tick_idx, end_ts)
            in zip(ready, due, strict=True)
        ]
        finalized = [future.result() for future in finalize_futures]

    coverage_results, crash_results = zip(*finalized, strict=True)
    coverage_snapshots = [snapshot for snapshot in coverage_results if snapshot is not None]
    crash_snapshots = [snapshot for snapshot in crash_results if snapshot is not None]

    LOG.debug(
        '\tSnapshot collection finished in %.1f seconds with %d coverage snapshots and %d crash snapshots',
        time.time() - start_time,
        len(coverage_snapshots),
        len(crash_snapshots),
    )
    return coverage_snapshots, crash_snapshots


def _collect_trial_input_files(
    *,
    db_path: Path,
    tick_idx: int,
    end_ts: int,
    trial: TrialInstance,
    replay_mode: bool,
) -> tuple[TrialInstance, Path, dict[str, Any] | None, dict[str, list[repro_ingest.DetectedFile]]]:
    '''Collect one trial's newly visible corpus and crash files.'''
    snapshot_dir = trial.layout.snapshots_dir / f'snap_{tick_idx:06d}'

    with open_db(db_path) as db:
        previous_snapshot = db_snapshot.latest_trial_snapshot(db, trial_row_id=trial.db_id)

    start_ts = trial.start_ts - 1 if previous_snapshot is None else int(previous_snapshot['ts'])
    input_files: dict[str, list[repro_ingest.DetectedFile]] = {}
    local_end_time = time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(end_ts))

    for kind, src_roots in (
        ('corpus', trial.layout.corpus_dirs),
        ('crashes', trial.layout.crashes_dirs),
    ):
        # The roots of a fuzzer that runs as several instances are collected as one, their files
        # named after their path below the common parent of the roots so that they do not collide.
        common_root = Path(os.path.commonpath(src_roots))
        input_files[kind] = [
            dataclasses.replace(file, rel_path=(src_root.relative_to(common_root) / file.rel_path).as_posix())
            for src_root in src_roots
            for file in (
                _detect_replay_files(kind=kind, trial=trial, src_root=src_root, start_ts=start_ts, end_ts=end_ts)
                if replay_mode
                else repro_ingest.detect_new_files(kind=kind, src_root=src_root, start_ts=start_ts, end_ts=end_ts)
            )
        ]
        if len(src_roots) > 1:
            # Every instance starts from the seeds and takes over what the others found when they
            # sync; a single instance would have kept each of those inputs once, the first time.
            digests_path = trial.layout.trial_dir / f'{kind}_digests.txt'
            seen = set(digests_path.read_text(encoding='utf-8').split()) if digests_path.is_file() else set()
            unique_files = []
            for file in sorted(input_files[kind], key=lambda file: file.mtime_ns):
                try:
                    digest = hashlib.sha256(file.abs_src.read_bytes()).hexdigest()
                except OSError:
                    continue
                if digest not in seen:
                    seen.add(digest)
                    unique_files.append((file, digest))
            with digests_path.open('a', encoding='utf-8') as digests:
                digests.writelines(f'{digest}\n' for _, digest in unique_files)
            input_files[kind] = [file for file, _ in unique_files]
        if kind == 'crashes':
            input_files[kind] = [
                file for file in input_files[kind]
                if not Path(file.rel_path).name.startswith(trial.config.output_paths.non_crash_prefixes)
            ]

        LOG.debug(
            f'\t\tDetected {len(input_files[kind])} new {kind} files for trial {trial.config.trial_key} '
            f'from {local_end_time}'
        )

    return trial, snapshot_dir, previous_snapshot, input_files


def _save_trial_snapshot(
    *,
    db_path: Path,
    run_id: str,
    tick_idx: int,
    end_ts: int,
    trial: TrialInstance,
    snapshot_dir: Path,
    previous_snapshot: dict[str, Any] | None,
    detected_by_kind: dict[str, list[repro_ingest.DetectedFile]],
    processed_by_kind: dict[str, list[Path]],
) -> tuple[TrialCoverageSnapshot | None, TrialCrashSnapshot | None]:
    '''Store one collected trial snapshot and return its pending work.'''
    # The final tick comes when the whole campaign ends, possibly long after the trial; the trial
    # is snapshotted at its end, while its files were still collected up to the tick.
    end_ts = min(end_ts, trial.start_ts + trial.config.trial_timeout)
    prev_corpus_count = 0 if previous_snapshot is None else _safe_int(previous_snapshot.get('corpus_files')) or 0
    prepared_corpus_count = len(processed_by_kind['corpus'])
    stats = _read_stats(trial, tick_ts=end_ts)
    custom_metrics = _read_custom_metrics(trial, snapshot_dir=snapshot_dir, tick_ts=end_ts)
    if custom_metrics is not None:
        stats = dict(stats)
        stats['custom_metrics'] = custom_metrics
        custom_metrics_size = len(
            json.dumps(custom_metrics, sort_keys=True, separators=(',', ':'), default=str).encode('utf-8')
        )
        if custom_metrics_size > CUSTOM_METRICS_WARN_BYTES:
            LOG.warning(
                'Custom metrics payload for trial_row_id=%s is %s bytes; the soft limit is %s bytes.',
                trial.db_id,
                custom_metrics_size,
                CUSTOM_METRICS_WARN_BYTES,
            )

    with open_db(db_path) as db:
        snapshot_id = db_snapshot.save_snapshot_data(
            db,
            db_snapshot.SnapshotRecord(
                trial_db_id=trial.db_id,
                tick_idx=tick_idx,
                end_ts=end_ts,
                corpus_files=prev_corpus_count + len(detected_by_kind['corpus']),
                execs_done=_safe_int(stats.get('execs_done')),
                stats=stats,
                crashes=len(detected_by_kind['crashes']),
                hangs=0,
            ),
        )
        if snapshot_id <= 0:
            raise RuntimeError(f'Could not save snapshot data for {tick_idx}. tick.')

        coverage_snapshot = _build_trial_coverage_snapshot(
            db=db,
            run_id=run_id,
            trial=trial,
            snapshot_id=snapshot_id,
            snapshot_dir=snapshot_dir,
            tick_idx=tick_idx,
            prepared_corpus_count=prepared_corpus_count,
            previous_snapshot=previous_snapshot,
        )

    return coverage_snapshot, _build_trial_crash_snapshot(
        trial=trial,
        snapshot_id=snapshot_id,
        snapshot_dir=snapshot_dir,
        tick_idx=tick_idx,
        crash_files=processed_by_kind['crashes'],
    )


def _build_trial_coverage_snapshot(
    *,
    db: DB,
    run_id: str,
    trial: TrialInstance,
    snapshot_id: int,
    snapshot_dir: Path,
    tick_idx: int,
    prepared_corpus_count: int,
    previous_snapshot: dict[str, Any] | None,
) -> TrialCoverageSnapshot | None:
    if prepared_corpus_count > 0:
        return TrialCoverageSnapshot(
            trial=trial,
            snapshot_id=snapshot_id,
            snapshot_dir=snapshot_dir,
            tick_idx=tick_idx,
        )

    if previous_snapshot is None:
        db_snapshot.copy_seed_baseline_coverage_fields(
            db,
            run_id=run_id,
            fuzzer=trial.config.case.fuzzer.id,
            benchmark=trial.config.fuzz_target.benchmark.name,
            fuzz_target=trial.config.fuzz_target.fuzz_target,
            snapshot_id=snapshot_id,
        )
    else:
        db_snapshot.copy_previous_coverage_fields(
            db,
            trial_row_id=trial.db_id,
            snapshot_id=snapshot_id,
        )

    return None


def _build_trial_crash_snapshot(
    *,
    trial: TrialInstance,
    snapshot_id: int,
    snapshot_dir: Path,
    tick_idx: int,
    crash_files: list[Path],
) -> TrialCrashSnapshot | None:
    if not crash_files:
        return None

    snapshot_crashes_dir = snapshot_dir / 'crashes'
    snapshot_crash_files = [
        repro_ingest.DetectedFile(
            rel_path=path.relative_to(snapshot_crashes_dir).as_posix(),
            abs_src=path,
            mtime_ns=path.stat().st_mtime_ns,
        )
        for path in crash_files
    ]
    return TrialCrashSnapshot(
        trial=trial,
        snapshot_id=snapshot_id,
        snapshot_dir=snapshot_dir,
        tick_idx=tick_idx,
        crash_files=snapshot_crash_files,
    )


def _detect_replay_files(
    *,
    kind: str,
    trial: TrialInstance,
    src_root: Path,
    start_ts: int,
    end_ts: int,
) -> list[repro_ingest.DetectedFile]:
    start_ns = start_ts * 1_000_000_000
    end_ns = end_ts * 1_000_000_000
    detected = [
        repro_ingest.DetectedFile(rel_path=rel_path, abs_src=src, mtime_ns=mtime_ns)
        for mtime_ns, rel_path in _replay_timeline_entries(trial=trial, src_root=src_root)
        for src in [src_root / rel_path]
        if start_ns < mtime_ns <= end_ns and src.is_file()
    ]
    LOG.debug(
        'Detected %d new/changed %s files in %s from %s',
        len(detected),
        kind,
        src_root,
        time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(start_ts)),
    )
    return detected


def _replay_timeline_entries(*, trial: TrialInstance, src_root: Path) -> list[tuple[int, str]]:
    timeline_path = trial.layout.trial_dir / 'replay_timeline.json'
    raw = json.loads(timeline_path.read_text(encoding='utf-8'))
    raw_times = raw.get('file_times_ns') or {}
    prefix_path = src_root.relative_to(trial.layout.fuzz_dir).as_posix()
    prefix = f'{prefix_path}/'
    entries = [
        (int(logical_ns), rel_text[len(prefix):])
        for rel_path, logical_ns in raw_times.items()
        for rel_text in [str(rel_path).replace('\\', '/')]
        if rel_text.startswith(prefix)
    ]
    return sorted(entries)


def _read_stats(trial: TrialInstance, *, tick_ts: int) -> dict[str, Any]:
    try:
        stats = (
            FuzzerLoader(trial.fuzzer_dirs)
            .load(trial.config.case.fuzzer.name)
            .stats(trial.layout.trial_dir, cutoff_elapsed_s=tick_ts - trial.start_ts)
            or {}
        )
        json.dumps(stats, allow_nan=False, default=str)
        return stats if isinstance(stats, dict) else {}
    except Exception as exc:
        LOG.warning(
            'Failed to get stats from %s adapter for trial_row_id=%s: %s',
            trial.config.case.fuzzer.name,
            trial.db_id,
            exc,
        )
        return {}


def _read_custom_metrics(trial: TrialInstance, *, snapshot_dir: Path, tick_ts: int) -> Any:
    try:
        custom_metrics = (
            FuzzerLoader(trial.fuzzer_dirs)
            .load(trial.config.case.fuzzer.name)
            .custom_metrics(
                trial.layout.trial_dir,
                snapshot_dir=snapshot_dir,
                cutoff_elapsed_s=tick_ts - trial.start_ts,
            )
        )
        json.dumps(custom_metrics, allow_nan=False, default=str)
        return custom_metrics
    except Exception as exc:
        LOG.warning(
            'Failed to get custom metrics from %s adapter for trial_row_id=%s: %s',
            trial.config.case.fuzzer.name,
            trial.db_id,
            exc,
        )
        return None


def _safe_int(value: Any) -> int | None:
    try:
        return int(value)
    except (TypeError, ValueError):
        return None
