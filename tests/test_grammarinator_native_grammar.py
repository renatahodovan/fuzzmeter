# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Tests for the native (stock) grammar variant of the Grammarinator fuzzers.'''

from __future__ import annotations

import unittest

from pathlib import Path
from unittest.mock import patch

import yaml

from fuzzers.grammarinator import common as grammarinator

ROOT = Path(__file__).resolve().parents[1]


class GrammarinatorNativeGrammarTest(unittest.TestCase):
    '''Verify that GRAMMAR_SOURCE native selects the GRAMMARINATOR_NATIVE_* settings.'''

    def test_native_settings_replace_the_adapted_grammar(self) -> None:
        env = {
            'GRAMMAR_SOURCE': 'native',
            'OTHER': 'kept',
            'GRAMMARINATOR_RULE': 'program',
            'GRAMMARINATOR_GENERATOR_GRAMMARS': ['adapted/A.g4'],
            'GRAMMARINATOR_SERIALIZER': 'adapted/ASerializer.hpp',
            'GRAMMARINATOR_CONFIG': 'adapted/AConfig.hpp',
            'GRAMMARINATOR_NATIVE_RULE': 'start_',
            'GRAMMARINATOR_NATIVE_GENERATOR_GRAMMARS': ['stock/A.g4'],
            'GRAMMARINATOR_NATIVE_SERIALIZER': 'grammarinator::runtime::SimpleSpaceSerializer',
        }
        with patch.object(grammarinator.utils, 'get_build_env', return_value=env):
            cfg = grammarinator._build_env_cfg()

        self.assertEqual(cfg, {
            'GRAMMAR_SOURCE': 'native',
            'OTHER': 'kept',
            'GRAMMARINATOR_RULE': 'start_',
            'GRAMMARINATOR_GENERATOR_GRAMMARS': ['stock/A.g4'],
            'GRAMMARINATOR_SERIALIZER': 'grammarinator::runtime::SimpleSpaceSerializer',
        })

    def test_adapted_grammar_is_the_default(self) -> None:
        env = {'GRAMMARINATOR_RULE': 'program', 'GRAMMARINATOR_NATIVE_RULE': 'start_'}
        with patch.object(grammarinator.utils, 'get_build_env', return_value=env):
            self.assertEqual(grammarinator._build_env_cfg(), env)

    def test_native_without_native_settings_fails(self) -> None:
        env = {'GRAMMAR_SOURCE': 'native', 'GRAMMARINATOR_RULE': 'program'}
        with patch.object(grammarinator.utils, 'get_build_env', return_value=env), self.assertRaises(RuntimeError):
            grammarinator._build_env_cfg()

    def test_native_grammar_files_exist(self) -> None:
        for name, fuzz_target in (('lua', 'fuzz_lua'), ('jerryscript', 'jerry')):
            benchmark = ROOT / 'benchmarks' / name
            data = yaml.safe_load((benchmark / 'benchmark.yaml').read_text(encoding='utf-8'))
            fuzzers = data['fuzz_targets'][fuzz_target]['fuzzers']
            for fuzzer in ('grammarinator', 'afl_grammarinator', 'libfuzzer_grammarinator'):
                env = fuzzers[fuzzer]['build']['env']
                cfg = grammarinator.native_cfg({**env, 'GRAMMAR_SOURCE': 'native'})
                self.assertEqual(cfg['GRAMMARINATOR_SERIALIZER'], 'grammarinator::runtime::SimpleSpaceSerializer')
                self.assertNotIn('GRAMMARINATOR_CONFIG', cfg)
                for path in [*cfg['GRAMMARINATOR_PARSER_GRAMMARS'], *cfg['GRAMMARINATOR_GENERATOR_GRAMMARS']]:
                    self.assertTrue((benchmark / path).is_file(), f'{name}: {path}')


if __name__ == '__main__':
    unittest.main()
