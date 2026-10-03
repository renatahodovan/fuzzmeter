# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''AFL++ with ATNwalk, the grammar mutator walking the ATN of an ANTLR grammar.'''

from __future__ import annotations

import os
import shutil
import subprocess

from pathlib import Path

from fuzzers.aflplusplus.build import build as aflplusplus_build
from fuzzers.bnf import convert
from fuzzmeter.resources.instrumentation import utils

ATNWALK_DIR = Path('/atnwalk')


def build(*args: str) -> None:
    '''Build the ATNwalk server and decoder of the target's grammar, then the AFL++ target.'''
    cfg = utils.get_build_env()
    grammars = ATNWALK_DIR / 'grammars'
    shutil.rmtree(grammars, ignore_errors=True)
    grammars.mkdir()
    if cfg.get('GRAMMAR_SOURCE', 'antlr') == 'native':
        grammar = Path(shutil.copy2(cfg['ATNWALK_NATIVE_GRAMMAR'], grammars))
    else:
        src = Path(os.environ['SRC'])
        grammar = convert.convert(
            [str(src / path) for path in cfg['ANTLR_GRAMMARS']], cfg['ANTLR_RULE'], 'antlr', grammars / 'Conv.g4', name='Conv',
            spaces=cfg.get('ANTLR_SPACES', True),
        )
    # build.bash builds every grammar of the grammars directory; static binaries need nothing in the runner image.
    # ANTLR reads the grammar in the default charset of the JVM, which is ASCII without a locale.
    subprocess.check_call(
        ['bash', str(ATNWALK_DIR / 'build.bash')], cwd=ATNWALK_DIR,
        env={**os.environ, 'CGO_ENABLED': '0', 'LC_ALL': 'C.UTF-8'},
    )

    aflplusplus_build.build(*args)

    out = Path(os.environ['OUT'])
    bin_dir = ATNWALK_DIR / 'build' / grammar.stem.lower() / 'bin'
    shutil.copy2(bin_dir / 'server', out / 'atnwalk-server')
    shutil.copy2(bin_dir / 'decode', out / 'atnwalk-decode')
    shutil.copy2('/afl/custom_mutators/atnwalk/atnwalk.so', out / 'atnwalk.so')
