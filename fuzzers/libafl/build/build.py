# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''LibAFL's havoc mutations driving an AFL++ target through LibAFL's forkserver executor.'''

from __future__ import annotations

import os
import shutil

from pathlib import Path

from fuzzers.aflplusplus.build import build as aflplusplus_build

LIBAFL_DIR = Path('/libafl')


def build(*args: str) -> None:
    '''Build the AFL++ target and put the LibAFL fuzzer named like the fuzzer into /out.'''
    aflplusplus_build.build(*args)
    fuzzer = os.environ['FUZZER']
    shutil.copy2(LIBAFL_DIR / 'target' / 'release' / fuzzer, Path(os.environ['OUT']) / fuzzer)
