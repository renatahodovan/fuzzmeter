# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Nautilus 2.0, the grammar-based fuzzer, driving an AFL++ classic target through its forkserver.'''

from __future__ import annotations

import os
import shutil

from pathlib import Path

from fuzzers.aflplusplus.build import build as aflplusplus_build
from fuzzers.bnf import convert
from fuzzmeter.resources.instrumentation import utils

NAUTILUS_DIR = Path('/nautilus')


def build(*args: str) -> None:
    '''Build the AFL++ target, then put Nautilus and the grammar of the target into /out.'''
    out = Path(os.environ['OUT'])
    cfg = utils.get_build_env()
    if cfg.get('GRAMMAR_SOURCE', 'antlr') == 'native':
        # Nautilus's own grammars are Python scripts.
        shutil.copy2(cfg['NAUTILUS_NATIVE_GRAMMAR'], out / 'nautilus_grammar.py')
    else:
        src = Path(os.environ['SRC'])
        convert.convert(
            [str(src / path) for path in cfg['ANTLR_GRAMMARS']],
            cfg['ANTLR_RULE'],
            'nautilus',
            out / 'nautilus_grammar.json',
            spaces=cfg.get('ANTLR_SPACES', True),
        )

    aflplusplus_build.build(*args)

    shutil.copy2(NAUTILUS_DIR / 'target' / 'release' / 'fuzzer', out / 'nautilus')
