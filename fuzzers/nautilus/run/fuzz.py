# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Nautilus 2.0, the grammar-based fuzzer, driving an AFL++ classic target through its forkserver.'''

from __future__ import annotations

import collections
import json
import logging
import re
import shlex
import subprocess

from pathlib import Path
from typing import Any

from fuzzmeter.resources.instrumentation import utils

LOG = logging.getLogger(__name__)

# Nautilus redraws a status screen on stdout every second; the log keeps one summary line per interval.
LOG_INTERVAL_S = 10
_ANSI = re.compile(r'\x1b\[[0-9;]*[A-Za-z]')
_RUN_TIME = re.compile(r'^Run Time: (\d+) days, (\d+) hours, (\d+) minutes, (\d+) seconds')
_EXECS = re.compile(r'^Execution Count:\s+(\d+)')
_SUMMARY = re.compile(r'^nautilus: elapsed_s=(\d+) execs_done=(\d+)$', re.MULTILINE)


def fuzz(input_corpus: str, output_corpus: str, target_binary: str, input_mode: str) -> None:
    '''Run Nautilus on the target; it cannot import seeds, so the input corpus is not used.'''
    del input_mode
    if any(Path(input_corpus).iterdir()):
        LOG.warning('Nautilus cannot start from seeds, ignoring %s', input_corpus)
    utils.apply_configured_env(utils.get_runtime_env())

    out = Path(output_corpus)
    # Nautilus passes the input on stdin and replaces the whole environment of the target: the
    # wrapper selects the old forkserver protocol and makes libAFLDriver read stdin.
    wrapper = out / 'target.sh'
    wrapper.write_text(f'#!/bin/sh\nexport AFL_OLD_FORKSERVER=1\nexec {shlex.quote(target_binary)} -\n', encoding='utf-8')
    wrapper.chmod(0o755)
    timeout_ms = max(1, int(utils.get_fuzz_target_timeout_s(default=1.0) * 1000))
    # The largest tree in nodes: the default of Nautilus, unless a campaign sets NAUTILUS_MAX_TREE_SIZE.
    max_tree_size = int(utils.get_runtime_env().get('NAUTILUS_MAX_TREE_SIZE', 1000))
    config = out / 'config.ron'
    config.write_text(
        'Config(\n'
        f'    path_to_bin_target: {json.dumps(str(wrapper))},\n'
        '    arguments: [],\n'
        f'    path_to_grammar: {json.dumps(str(next(Path("/out").glob("nautilus_grammar.*"))))},\n'
        f'    path_to_workdir: {json.dumps(str(out))},\n'
        '    number_of_threads: 1,\n'
        f'    timeout_in_millis: {timeout_ms},\n'
        '    bitmap_size: 65536,\n'
        '    thread_size: 4194304,\n'
        '    number_of_generate_inputs: 100,\n'
        f'    max_tree_size: {max_tree_size},\n'
        '    number_of_deterministic_mutations: 1,\n'
        ')\n',
        encoding='utf-8',
    )

    command = ['/out/nautilus', '-c', str(config)]
    print('Running Nautilus command:', ' '.join(command), flush=True)
    with subprocess.Popen(command, stdout=subprocess.PIPE, text=True, errors='replace') as process:
        assert process.stdout is not None
        # The last lines of Nautilus tell why it stopped, if it did.
        tail: collections.deque[str] = collections.deque(maxlen=50)
        elapsed_s = None
        logged_s = -LOG_INTERVAL_S
        for raw_line in process.stdout:
            line = _ANSI.sub('', raw_line)
            tail.append(line)
            if match := _RUN_TIME.match(line):
                days, hours, minutes, seconds = map(int, match.groups())
                elapsed_s = ((days * 24 + hours) * 60 + minutes) * 60 + seconds
            elif (match := _EXECS.match(line)) and elapsed_s is not None and elapsed_s >= logged_s + LOG_INTERVAL_S:
                print(f'nautilus: elapsed_s={elapsed_s} execs_done={match.group(1)}', flush=True)
                logged_s = elapsed_s
    utils.report_exit(command, process.returncode, stdout=''.join(tail))


def get_output_paths(live_out: Path, runtime_config: dict[str, Any]) -> dict[str, Any]:
    '''Return the Nautilus output directories; all of them hold unparsed inputs.'''
    p = Path(live_out) / 'outputs'
    return {
        'corpus_root': p / 'queue',
        'crashes_root': p / 'signaled',
        'hangs_root': p / 'timeout',
    }


def get_stats(trial_root: Path) -> dict[str, Any]:
    '''Return the last statistics Nautilus reported.'''
    return get_stats_until(trial_root)


def get_stats_until(trial_root: Path, *, cutoff_elapsed_s: int | None = None) -> dict[str, Any]:
    '''Return the last statistics Nautilus reported up to the selected elapsed time.'''
    log = Path(trial_root) / 'logs' / 'fuzzer.log'
    if not log.exists():
        return {}
    latest = None
    for match in _SUMMARY.finditer(log.read_text(encoding='utf-8', errors='replace')):
        if cutoff_elapsed_s is None or int(match.group(1)) <= cutoff_elapsed_s:
            latest = match
    if latest is None:
        return {}
    elapsed_s, execs_done = int(latest.group(1)), int(latest.group(2))
    # Nautilus's own rate is a moving average of single executions that ignores its own overhead.
    return {'execs_done': float(execs_done), 'execs_per_sec': execs_done / max(1, elapsed_s)}
