# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''LibAFL's port of Nautilus driving an AFL++ target through LibAFL's forkserver executor.'''

from __future__ import annotations

import os
import shutil

from pathlib import Path

from fuzzers.bnf import convert, seed_trees
from fuzzers.libafl.build import build as libafl_build
from fuzzmeter.resources.instrumentation import utils


def build(*args: str) -> None:
    '''Put the Nautilus grammar of the target into /out, then build like libafl.

    The converted grammar is a Python grammar, whose regular expression rules hold the texts of
    the tokens of the seeds that the grammar does not list. With the parser grammars of the
    target, the seeds become Nautilus inputs in /out/libafl_nautilus_seed_trees/<target>/trees.
    '''
    out = Path(os.environ['OUT'])
    src = Path(os.environ['SRC'])
    cfg = utils.get_build_env()
    antlr = cfg.get('GRAMMAR_SOURCE', 'antlr') == 'antlr'
    if not antlr:
        # Nautilus's own grammars are Python scripts.
        shutil.copy2(cfg['LIBAFL_NAUTILUS_NATIVE_GRAMMAR'], out / 'libafl_nautilus_grammar.py')
    else:
        convert.convert(
            [str(src / path) for path in cfg['ANTLR_GRAMMARS']],
            cfg['ANTLR_RULE'],
            'nautilus_python',
            out / 'libafl_nautilus_grammar.py',
            spaces=cfg.get('ANTLR_SPACES', True),
        )

    libafl_build.build(*args)

    # The benchmark build writes the seed corpus archives, so they become trees only now.
    if antlr and cfg.get('ANTLR_PARSER_GRAMMARS'):
        raw = convert.from_antlr([str(src / path) for path in cfg['ANTLR_GRAMMARS']], cfg['ANTLR_RULE'],
                                 spaces=cfg.get('ANTLR_SPACES', True))
        rules = convert.tokenize(raw, convert.TOKENS)
        carriers = convert.open_tokens(raw)
        seed_trees.build(
            out_dir=out,
            dest=out / 'libafl_nautilus_seed_trees',
            seed_trees=seed_trees.Derivations(
                parser_grammars=[str(src / path) for path in cfg['ANTLR_PARSER_GRAMMARS']],
                rule=cfg['ANTLR_RULE'],
                rules=rules,
                open_tokens=carriers,
                separator=' ',
                write_tree=seed_trees.nautilus_writer(rules, carriers),
            ),
            cache_trees=cfg.get('SEED_TREES_CACHE', True) is not False,
        )
