# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''LibAFL's port of Nautilus driving an AFL++ target through LibAFL's forkserver executor.'''

from __future__ import annotations

from pathlib import Path

from fuzzers.libafl.run.fuzz import fuzz as libafl_fuzz
from fuzzers.libafl.run.fuzz import get_output_paths, get_stats, get_stats_until

__all__ = ['fuzz', 'get_output_paths', 'get_stats', 'get_stats_until']


def fuzz(input_corpus: str, output_corpus: str, target_binary: str, input_mode: str) -> None:
    '''Run the LibAFL Nautilus fuzzer with the grammar of the target, from the trees of the seeds if the build made them.'''
    grammar = next(Path('/out').glob('libafl_nautilus_grammar.*'))
    flags = ['-g', str(grammar)]
    trees = Path('/out') / 'libafl_nautilus_seed_trees' / Path(target_binary).name / 'trees'
    if trees.is_dir():
        flags.extend(['--trees', str(trees)])
    libafl_fuzz(input_corpus, output_corpus, target_binary, input_mode, flags=tuple(flags))
