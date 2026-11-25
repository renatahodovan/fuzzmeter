# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''AFL++ with Grammar-Mutator: plain AFL++ runs, the mutator is selected by run.yaml.'''

from __future__ import annotations

import shutil

from pathlib import Path

from fuzzers.aflplusplus.run.fuzz import fuzz as aflplusplus_fuzz
from fuzzers.aflplusplus.run.fuzz import get_custom_metrics, get_output_paths, get_stats, get_stats_until
from fuzzmeter.resources.instrumentation import utils

__all__ = ['fuzz', 'get_custom_metrics', 'get_output_paths', 'get_stats', 'get_stats_until']


def fuzz(input_corpus: str, output_corpus: str, target_binary: str, input_mode: str) -> None:
    '''Run AFL++ with Grammar-Mutator, from the trees that the build made, of the seeds or of its generator.

    As Grammar-Mutator's README describes for trees made in advance, the trees go to the trees
    directory of the output directory, where Grammar-Mutator looks up the tree of an initial queue
    entry by the name of its seed, and the seeds are the texts of the trees. With
    GRAMMAR_MUTATOR_SEED_TREES set to 0, the same seeds start without their trees, and
    Grammar-Mutator parses them itself while it fuzzes, which measures what the trees made in
    advance save.
    '''
    seeds = Path('/out') / 'grammar_mutator_seed_trees' / Path(target_binary).name
    if seeds.is_dir():
        if str(utils.get_runtime_env().get('GRAMMAR_MUTATOR_SEED_TREES', 1)) != '0':
            shutil.copytree(seeds / 'trees', Path(output_corpus) / 'default' / 'trees', dirs_exist_ok=True)
        input_corpus = str(seeds / 'seeds')
    aflplusplus_fuzz(input_corpus, output_corpus, target_binary, input_mode)
