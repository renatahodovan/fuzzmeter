# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''AFL++ with Gramatron, the grammar automaton mutator.'''

from __future__ import annotations

import json
import os
import shutil
import subprocess

from pathlib import Path
from typing import Any

from fuzzers.aflplusplus.build import build as aflplusplus_build
from fuzzers.bnf import convert
from fuzzmeter.resources.instrumentation import utils

GRAMATRON_DIR = Path('/afl/custom_mutators/gramatron')
ATNWALK_SCRIPTS_DIR = Path('/atnwalk-grammars/.script')


def cull_dead_ends(automaton: dict[str, Any]) -> None:
    '''Drop the transitions into the states without transitions, but the final state, until none is left.

    A stack limit leaves such dead ends in the automata of the ATNwalk scripts, and a walk into one
    crashes the mutator (Gramatron's own scripts cull them since AFL++ b5aab68).
    '''
    pda = automaton['pda']
    while True:
        live = {state for state, transitions in pda.items() if transitions} | {str(automaton['final_state'])}
        culled = {state: [t for t in transitions if str(t[1]) in live] for state, transitions in pda.items()}
        culled = {state: transitions for state, transitions in culled.items() if transitions}
        if culled == pda:
            break
        pda = culled
    if str(automaton['init_state']) not in pda:
        raise RuntimeError('The stack limit leaves no walk in the automaton')
    automaton['pda'] = pda


def build(*args: str) -> None:
    '''Build the Gramatron automaton of the target's grammar, then the AFL++ target.'''
    cfg = utils.get_build_env()
    out = Path(os.environ['OUT'])
    automaton = out / 'gramatron_automaton.json'
    if cfg.get('GRAMMAR_SOURCE', 'antlr') == 'native' and 'GRAMATRON_NATIVE_STACK_LIMIT' in cfg:
        # A Gramatron grammar of the ATNwalk evaluation, built with the scripts that built its
        # automata there, but with the stack limit of the benchmark.
        work = Path(os.environ['WORK']) / 'gramatron'
        work.mkdir(parents=True, exist_ok=True)
        gnf = work / 'native_gnf.json'
        gnf.write_text(subprocess.check_output(
            ['python3', str(ATNWALK_SCRIPTS_DIR / 'to_gnf.py'), cfg['GRAMATRON_NATIVE_GRAMMAR']], text=True,
        ), encoding='utf-8')
        subprocess.check_call(
            ['python3', str(ATNWALK_SCRIPTS_DIR / 'construct_automata.py'), '--gf', gnf.name,
             '--limit', str(cfg['GRAMATRON_NATIVE_STACK_LIMIT'])],
            cwd=work,
        )
        native = json.loads((work / 'native_gnf_automata.json').read_text(encoding='utf-8'))
        cull_dead_ends(native)
        automaton.write_text(json.dumps(native), encoding='utf-8')
    elif cfg.get('GRAMMAR_SOURCE', 'antlr') == 'native':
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
