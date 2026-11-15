# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''AFL++ with ATNwalk: the ATNwalk server runs next to afl-fuzz, which talks to it through its mutator.'''

from __future__ import annotations

import os
import subprocess
import tempfile
import time

from pathlib import Path

from fuzzers.aflplusplus.run import fuzz as aflplusplus_fuzzer
from fuzzers.aflplusplus.run.fuzz import get_custom_metrics, get_output_paths, get_stats, get_stats_until
from fuzzmeter.resources.instrumentation import utils

__all__ = ['fuzz', 'get_custom_metrics', 'get_output_paths', 'get_stats', 'get_stats_until']

DECODE_TIMEOUT_MS = 100
'''Deadline of the server for decoding one input, as in the ATNwalk evaluation (the server's own
default is 500), unless a campaign sets ATNWALK_DECODE_TIMEOUT_MS.'''


def fuzz(input_corpus: str, output_corpus: str, target_binary: str, input_mode: str) -> None:
    '''Run AFL++ with ATNwalk from encoded seeds, with the ATNwalk server alive meanwhile.'''
    # Raw inputs cannot be encoded reliably, so every seed is replaced by the encoding of
    # an input decoded from random bytes; a campaign can set the number of these random walks
    # in ATNWALK_INITIAL_WALKS.
    env = utils.get_runtime_env()
    seed_files = sum(1 for path in Path(input_corpus).rglob('*') if path.is_file())
    walks = int(env.get('ATNWALK_INITIAL_WALKS', 0)) or max(1, seed_files)
    seeds = Path(tempfile.mkdtemp(prefix='atnwalk-seeds-'))
    for index in range(walks):
        decoded = subprocess.run(['/out/atnwalk-decode', '-wb'], input=os.urandom(8), capture_output=True, check=True)
        (seeds / f'seed{index}').write_bytes(decoded.stderr)

    # The mutator connects to atnwalk.socket in the working directory of afl-fuzz, and it
    # already needs the server for the calibration of the seeds. Both run in the output
    # directory, the one place of the container that the trial user can write.
    cwd = Path(output_corpus)
    socket = cwd / 'atnwalk.socket'
    socket.unlink(missing_ok=True)
    timeout_ms = env.get('ATNWALK_DECODE_TIMEOUT_MS', DECODE_TIMEOUT_MS)
    server = subprocess.Popen(['/out/atnwalk-server', str(timeout_ms)], cwd=cwd)
    try:
        while not socket.exists():
            if server.poll() is not None:
                raise RuntimeError(f'ATNwalk server exited with code {server.returncode}')
            time.sleep(0.1)
        aflplusplus_fuzzer.fuzz(str(seeds), output_corpus, target_binary, input_mode, cwd=str(cwd))
    finally:
        server.kill()
        server.wait()
