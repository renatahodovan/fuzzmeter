# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''LibAFL's havoc mutations driving an AFL++ target through LibAFL's forkserver executor.'''

from __future__ import annotations

import json
import os
import subprocess

from pathlib import Path
from typing import Any

from fuzzmeter.resources.instrumentation import utils


def fuzz(input_corpus: str, output_corpus: str, target_binary: str, input_mode: str, flags: tuple[str, ...] = ()) -> None:
    '''Run the LibAFL fuzzer named like the fuzzer; ``flags`` are fuzzer specific options.'''
    utils.apply_configured_env(utils.get_runtime_env())
    utils.create_seed_file_for_empty_corpus(input_corpus)
    timeout_ms = max(1, int(utils.get_fuzz_target_timeout_s(default=1.0) * 1000))
    command = [f'/out/{os.environ["FUZZER"]}', '-i', input_corpus, '-o', output_corpus, '-t', str(timeout_ms)]
    # The campaign's target dictionary and the one the dict2file build mode collected.
    autodict = Path('/out/afl++.dict')
    for dictionary in (utils.get_dictionary_path(), autodict if autodict.is_file() else None):
        if dictionary:
            command.extend(['-x', str(dictionary)])
    command.extend([*flags, *utils.get_runtime_args(), target_binary])
    if input_mode == 'file':
        command.append('@@')
    print('Running LibAFL command:', ' '.join(command), flush=True)
    # LibAFL's forkserver creates its input file in the working directory, and the trial
    # container starts in /, which the trial user cannot write.
    result = subprocess.run(command, check=False, cwd=output_corpus)
    utils.report_exit(command, result.returncode)


def get_output_paths(live_out: Path, runtime_config: dict[str, Any]) -> dict[str, Any]:
    '''Return the directories the fuzzer dumps raw corpus entries and crashes to; hangs are not kept.'''
    p = Path(live_out)
    return {
        'corpus_root': p / 'corpus',
        'crashes_root': p / 'crashes',
        'hangs_root': p / 'hangs',
    }


def get_stats(trial_root: Path) -> dict[str, Any]:
    '''Return the last statistics record of the fuzzer.'''
    return get_stats_until(trial_root)


def get_stats_until(trial_root: Path, *, cutoff_elapsed_s: int | None = None) -> dict[str, Any]:
    '''Return the last statistics record of the fuzzer up to the selected elapsed time.'''
    stats = Path(trial_root) / 'work' / 'stats.jsonl'
    if not stats.exists():
        return {}
    latest = None
    for line in stats.read_text(encoding='utf-8', errors='replace').splitlines():
        try:
            record = json.loads(line)
        except json.JSONDecodeError:
            continue  # The fuzzer may be writing the last line.
        if cutoff_elapsed_s is None or record['run_time']['secs'] <= cutoff_elapsed_s:
            latest = record
    if latest is None:
        return {}
    return {
        'execs_done': float(latest['executions']),
        'execs_per_sec': latest['executions'] / max(1, latest['run_time']['secs']),
    }
