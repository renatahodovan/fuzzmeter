# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Classify the crashes of replayed inputs and persist the bug hits.'''

from __future__ import annotations

import hashlib
import json
import logging
import re
import shutil

from collections import Counter
from pathlib import Path
from typing import Any

from ..db import DB
from ..db.bug import BugRecord, ensure_bug, upsert_bug_hits, upsert_grafl_bug_origin
from ..trial.models import TrialInstance
from .coverage_measure import CRASHES_FILE, CoverageBatch
from .ingest import DetectedFile

LOG = logging.getLogger(__name__)

_ISSUE_ASAN = re.compile(r'ERROR:\s*AddressSanitizer:\s*([^\s]+)', re.IGNORECASE)
_ISSUE_UBSAN = re.compile(r'runtime error:\s*([^\n]+)', re.IGNORECASE)
_ISSUE_MSAN = re.compile(r'WARNING:\s*MemorySanitizer:\s*([^\n]+)', re.IGNORECASE)
# What the C and C++ runtimes and the checks of some targets print before they abort or trap; the
# sanitizer or the signal only says ABRT, ILL or TRAP.
# The first match wins, so pure virtual calls come before the terminate that libstdc++ prints after them.
_ABORT_MESSAGES = (
    # glibc assert() and libstdc++ assertions: "[prog: ]file:line: function: Assertion `expr' failed."
    (re.compile(r"([^\s:]+:\d+): .*?(Assertion [`'].*' failed)\.$", re.MULTILINE), r'\2 at \1'),
    (re.compile(r'pure virtual method called$|Pure virtual function called!$', re.MULTILINE), 'pure virtual method called'),
    (re.compile(r'deleted virtual method called$|Deleted virtual function called!$', re.MULTILINE), 'deleted virtual method called'),
    # The type of an uncaught exception, without its what() that often embeds input-dependent values.
    (re.compile(r"terminate called after throwing an instance of '(.*)'$", re.MULTILINE), r'uncaught exception of type \1'),
    (re.compile(r'libc\+\+abi: terminating (?:due to|with) uncaught exception of type (.*?)(?:: .*)?$', re.MULTILINE), r'uncaught exception of type \1'),
    (re.compile(r'terminate called without an active exception$|libc\+\+abi: terminating$', re.MULTILINE), 'terminate called without an active exception'),
    # JerryScript's JERRY_ASSERT: "ICE: Assertion 'expr' failed at file(function):line."
    (re.compile(r"ICE: (Assertion '.*' failed) at ([^\s(]+)\([^)]*\):(\d+)\.$", re.MULTILINE), r'\1 at \2:\3'),
    # LLVM's llvm_unreachable: "UNREACHABLE executed at file:line!"
    (re.compile(r'(UNREACHABLE executed) at (\S+:\d+)!$', re.MULTILINE), r'\1 at \2'),
    # V8's CHECK and DCHECK: "# Fatal error in file, line N" then "# Check failed: expr[ (a vs. b)]."; the
    # compared values are dropped like what().
    (re.compile(r'^# Fatal error in (\S+), line (\d+)\n# (.*?)(?: \(.* vs\. .*\))?\.?$', re.MULTILINE), r'\3 at \1:\2'),
)
_ANY_FUNC = re.compile(r'^\s*#\d+\s+0x[0-9a-fA-F]+\s+in\s+([^\s(]+).*?/src/')
_MAX_COMPONENT = 120
# Workers run on Linux; the host's signal numbers can differ (e.g. macOS SIGBUS).
_CRASH_SIGNALS = {4, 5, 6, 7, 8, 11}  # SIGILL, SIGTRAP, SIGABRT, SIGBUS, SIGFPE, SIGSEGV.


def save_crash_hits(
    *,
    db: DB,
    run_id: str,
    trial: TrialInstance,
    snapshot_id: int,
    reproduced: list[tuple[str, dict[str, Any], int]],
) -> None:
    '''Persist the combined reproduction results of one complete snapshot.'''
    config = trial.config
    hits, bug_data_by_key = _collect_bug_hits(reproduced)
    bug_ids_by_key: dict[str, int] = {}

    for bug_key, count in hits.items():
        bug_data = bug_data_by_key[bug_key]
        metadata = bug_data['metadata']
        bug_id = ensure_bug(
            db,
            BugRecord(
                run_id=run_id,
                fuzzer=config.case.fuzzer.id,
                benchmark=config.fuzz_target.benchmark.name,
                fuzz_target=config.fuzz_target.fuzz_target,
                bug_key=bug_key,
                issue_type=metadata['issue_type'],
                top_func=metadata['top_func'],
                frames=metadata['frames'],
                output=metadata['output'],
                first_seen_ts=bug_data['first_seen_ts'],
                first_seen_snapshot_id=snapshot_id,
            ),
        )
        upsert_bug_hits(db, bug_id=bug_id, snapshot_id=snapshot_id, hits=count)
        bug_ids_by_key[bug_key] = bug_id

    if trial.config.case.fuzzer.name == 'afl_grammarinator':
        for bug_key, metadata, first_seen_ts in reproduced:
            if metadata.get('afl_crash_file'):
                match = re.search(r'(?:^|,)time:(\d+)(?:,|$)', metadata['afl_crash_file'])
                discovery_ts = trial.start_ts + int(match.group(1)) // 1000 if match else first_seen_ts
                upsert_grafl_bug_origin(
                    db,
                    bug_id=bug_ids_by_key[bug_key],
                    trial_id=trial.db_id,
                    source_name=metadata['afl_crash_file'],
                    first_seen_ts=discovery_ts,
                )


def _collect_bug_hits(
    reproduced: list[tuple[str, dict[str, Any], int]],
) -> tuple[Counter, dict[str, dict[str, Any]]]:
    hits: Counter = Counter()
    bug_data_by_key: dict[str, dict[str, Any]] = {}

    for bug_key, bug_metadata, first_seen_ts in reproduced:
        hits[bug_key] += 1
        bug_data = bug_data_by_key.get(bug_key)
        if bug_data is None or first_seen_ts < bug_data['first_seen_ts']:
            bug_data_by_key[bug_key] = {'metadata': bug_metadata, 'first_seen_ts': first_seen_ts}

    return hits, bug_data_by_key


def classify_batch_crashes(*, batch: CoverageBatch, snapshot_dir: Path) -> list[tuple[str, dict[str, Any], int]]:
    '''Classify the crashes that the replay of one batch of a trial snapshot reported.

    The crashes of the fuzzer must reproduce; a corpus input that crashes the sanitized build is a
    crash the fuzzer did not see, and is kept with the crashes of the snapshot as its evidence.
    '''
    worker_outputs = json.loads(
        (batch.diagnostics_dir / 'out' / CRASHES_FILE).read_text(encoding='utf-8', errors='replace')
    )
    results: list[tuple[str, dict[str, Any], int]] = []
    for worker_output in worker_outputs:
        input_path = batch.inputs[worker_output['index']]
        input_root = snapshot_dir / ('crashes' if batch.crash_inputs else 'corpus')
        new_file = DetectedFile(
            rel_path=input_path.relative_to(input_root).as_posix(),
            abs_src=input_path,
            mtime_ns=input_path.stat().st_mtime_ns,
        )
        classified = _classify_crash_output(
            new_file=new_file,
            output=(worker_output.get('stdout') or '') + (worker_output.get('stderr') or ''),
            returncode=worker_output['returncode'],
            artifact_dir=snapshot_dir / '.artifacts' / 'crash-repro',
        )
        if classified is None:
            if batch.crash_inputs:
                LOG.warning('Crash did not reproduce for %s: returncode=%s', input_path, worker_output['returncode'])
            continue
        if not batch.crash_inputs:
            crash_copy = snapshot_dir / 'crashes' / new_file.rel_path
            crash_copy.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(input_path, crash_copy)
        else:
            classified[1]['afl_crash_file'] = input_path.name
        results.append(classified)
    return results


def _classify_crash_output(
    *,
    new_file: DetectedFile,
    output: str,
    returncode: int | None,
    artifact_dir: Path,
) -> tuple[str, dict[str, Any], int] | None:
    '''Classify a sanitizer report or a crash signal; a timeout (no return code) is neither.'''
    issue = None
    for regex in (_ISSUE_ASAN, _ISSUE_MSAN, _ISSUE_UBSAN):
        match = regex.search(output)
        if match:
            issue = match.group(1).strip()
            break

    if returncode is None or (issue is None and -returncode not in _CRASH_SIGNALS):
        return None
    if issue in ('ABRT', 'ILL', 'TRAP') or (issue is None and returncode in (-4, -5, -6)):  # SIGILL, SIGTRAP, SIGABRT
        for regex, template in _ABORT_MESSAGES:
            match = regex.search(output)
            if match:
                issue = match.expand(template)
                break
    issue = issue or 'crash'

    frames: list[str] = []
    for line in output.splitlines():
        match = _ANY_FUNC.match(line)
        if match:
            frames.append(match.group(1).strip())
            if len(frames) >= 5:
                break

    top_func = frames[0] if frames else 'unknown'
    bug_key = f'{issue}|{",".join(frames)}'

    safe_input_id = re.sub(r'\s+', '_', new_file.rel_path.replace('/', '_').replace('\\', '_'))
    if len(safe_input_id) > _MAX_COMPONENT:
        safe_input_id = (
            safe_input_id[:_MAX_COMPONENT]
            + '_'
            + hashlib.sha1(new_file.rel_path.encode()).hexdigest()[:12]
        )
    output_dir = artifact_dir / safe_input_id
    output_dir.mkdir(parents=True, exist_ok=True)
    (output_dir / 'output.log').write_text(output, encoding='utf-8', errors='replace')

    first_seen_ts = int(new_file.mtime_ns // 1_000_000_000)
    return (
        bug_key,
        {
            'issue_type': issue,
            'top_func': top_func,
            'frames': frames,
            'output': output,
        },
        first_seen_ts,
    )
