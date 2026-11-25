# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''AFL++ with Grammar-Mutator, the tree-based grammar mutator of the AFL++ project.'''

from __future__ import annotations

import os
import shutil
import subprocess

from pathlib import Path

from fuzzers.aflplusplus.build import build as aflplusplus_build
from fuzzers.bnf import convert, seed_trees
from fuzzers.grammar_mutator.build.parse_trees import GrammarMutatorTrees
from fuzzmeter.resources.instrumentation import utils

GRAMMAR_MUTATOR_DIR = Path('/grammar-mutator')


def build(*args: str) -> None:
    '''Build Grammar-Mutator for the grammar of the target, then the AFL++ target.

    The seeds become trees of the grammar in /out/grammar_mutator_seed_trees/<target>, parsed as
    Grammar-Mutator parses them (see parse_trees.py). With the converted grammar and the parser
    grammars of the target, the seeds that have derivations of the converted grammar become the
    derivations and their canonical forms instead. Without seeds, the inputs and the trees of
    Grammar-Mutator's own generator take their place.
    '''
    cfg = utils.get_build_env()
    src = Path(os.environ['SRC'])
    out = Path(os.environ['OUT'])
    antlr = cfg.get('GRAMMAR_SOURCE', 'antlr') == 'antlr'
    if not antlr:
        grammar = Path(cfg['GRAMMAR_MUTATOR_NATIVE_GRAMMAR'])
    else:
        grammar = convert.convert(
            [str(src / path) for path in cfg['ANTLR_GRAMMARS']],
            cfg['ANTLR_RULE'],
            'grammar_mutator',
            Path(os.environ['WORK']) / 'grammar_mutator.json',
            spaces=cfg.get('ANTLR_SPACES', True),
        )
    subprocess.check_call([
        'make', '-C', str(GRAMMAR_MUTATOR_DIR), f'-j{os.environ.get("FM_BUILD_JOBS", "1")}',
        f'GRAMMAR_FILE={grammar}', 'GRAMMAR_FILENAME=fuzzmeter',
    ])

    aflplusplus_build.build(*args)

    shutil.copy2(GRAMMAR_MUTATOR_DIR / 'src' / 'libgrammarmutator-fuzzmeter.so', out / 'grammar_mutator.so')
    # The benchmark build writes the seed corpus archives, so they become trees only now.
    derivations = None
    if antlr and cfg.get('ANTLR_PARSER_GRAMMARS'):
        raw = convert.from_antlr([str(src / path) for path in cfg['ANTLR_GRAMMARS']], cfg['ANTLR_RULE'],
                                 spaces=cfg.get('ANTLR_SPACES', True))
        rules = convert.tokenize(raw, convert.TOKENS)
        derivations = seed_trees.Derivations(
            parser_grammars=[str(src / path) for path in cfg['ANTLR_PARSER_GRAMMARS']],
            rule=cfg['ANTLR_RULE'],
            rules=rules,
            open_tokens=convert.open_tokens(raw),
            separator=' ',
            write_tree=seed_trees.grammar_mutator_writer(rules),
        )
    seed_trees.build(
        out_dir=out,
        dest=out / 'grammar_mutator_seed_trees',
        # The make above translated the grammar of the target into the ANTLR grammar of Grammar-Mutator.
        seed_trees=GrammarMutatorTrees(GRAMMAR_MUTATOR_DIR / 'grammars' / 'Grammar.g4', derivations),
        cache_trees=cfg.get('SEED_TREES_CACHE', True) is not False,
    )
    if not any(out.glob('*_seed_corpus.zip')):
        # The placeholder input of AFL++ has no tree in a grammar that cannot parse it (no JavaScript
        # program of Grammar-Mutator's grammar is `hi`), and AFL++ then picks the skipped entry again
        # forever. Grammar-Mutator's README starts it from its generator instead, with a fixed seed here.
        generated = out / 'grammar_mutator_seed_trees' / os.environ['FUZZ_TARGET']
        for kind in ('seeds', 'trees'):
            (generated / kind).mkdir(parents=True, exist_ok=True)
        subprocess.check_call([
            str(GRAMMAR_MUTATOR_DIR / 'src' / 'grammar_generator-fuzzmeter'), '100', '1000',
            str(generated / 'seeds'), str(generated / 'trees'), '0',
        ])
        # The generator writes its files for the build user only (0600), the fuzzer runs as another.
        for path in generated.rglob('*'):
            if path.is_file():
                path.chmod(0o644)
