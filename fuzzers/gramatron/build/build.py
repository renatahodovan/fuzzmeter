# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''AFL++ with Gramatron, the grammar automaton mutator.'''

from __future__ import annotations

import os
import shutil
import subprocess

from pathlib import Path

from fuzzers.aflplusplus.build import build as aflplusplus_build
from fuzzers.bnf import convert
from fuzzmeter.resources.instrumentation import utils

GRAMATRON_DIR = Path('/afl/custom_mutators/gramatron')


def build(*args: str) -> None:
    '''Build the Gramatron automaton of the target's grammar, then the AFL++ target.'''
    cfg = utils.get_build_env()
    out = Path(os.environ['OUT'])
    automaton = out / 'gramatron_automaton.json'
    if cfg.get('GRAMMAR_SOURCE', 'antlr') == 'native':
        shutil.copy2(cfg['GRAMATRON_NATIVE_GRAMMAR'], automaton)
    else:
        work = Path(os.environ['WORK']) / 'gramatron'
        src = Path(os.environ['SRC'])
        grammar = convert.convert(
            [str(src / path) for path in cfg['ANTLR_GRAMMARS']], cfg['ANTLR_RULE'], 'gramatron', work / 'grammar.json',
            spaces=cfg.get('ANTLR_SPACES', True),
        )
        preprocess = GRAMATRON_DIR / 'preprocess'
        subprocess.check_call(
            ['python3', preprocess / 'gnf_converter.py', '--gf', grammar, '--out', 'gnf.json', '--start', 'n_start'],
            cwd=work,
        )
        subprocess.check_call(
            ['python3', preprocess / 'construct_automata.py', '--gf', 'gnf.json', '--limit', str(cfg['GRAMATRON_STACK_LIMIT'])],
            cwd=work,
        )
        shutil.copy2(work / 'gnf_automata.json', automaton)
        convert.restore_gramatron_escapes(automaton)

    aflplusplus_build.build(*args)

    shutil.copy2(GRAMATRON_DIR / 'gramatron.so', out / 'gramatron.so')
