# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Unit tests for the AFL++ fuzzer adapter.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch

from fuzzers.aflplusplus.run import fuzz as aflplusplus_fuzzer
from fuzzmeter.fuzzers.loader import FuzzerLoader


class AflplusplusFuzzerTest(unittest.TestCase):
    '''Verify the command line that the AFL++ adapter builds.'''

    def test_cmplog_build_is_found_in_the_runner_image(self) -> None:
        # The trials run a copy of the target binary, away from the build output of the image.
        with patch('os.path.exists', side_effect=lambda path: path == '/out/cmplog/target'), \
             patch.object(aflplusplus_fuzzer.afl_fuzzer, 'prepare_fuzz_environment'), \
             patch.object(aflplusplus_fuzzer.afl_fuzzer, 'run_afl_fuzz') as run_afl_fuzz, \
             patch.dict('os.environ', {'FM_FUZZER_RUNTIME_CONFIG_JSON': '{}'}, clear=True):
            aflplusplus_fuzzer.fuzz('in', 'out', '/run/built_bins/target', 'in_process')

        flags = run_afl_fuzz.call_args.kwargs['additional_flags']
        self.assertEqual('/out/cmplog/target', flags[flags.index('-c') + 1])


    def test_workers_fuzz_as_one_main_and_its_secondaries_with_the_same_flags(self) -> None:
        with patch('os.path.exists', side_effect=lambda path: path == '/out/cmplog/target'), \
             patch.object(aflplusplus_fuzzer.afl_fuzzer, 'prepare_fuzz_environment'), \
             patch.object(aflplusplus_fuzzer.afl_fuzzer, 'run_afl_fuzz') as run_afl_fuzz, \
             patch.dict('os.environ', {'FM_FUZZER_RUNTIME_CONFIG_JSON': '{"workers": 3}'}, clear=True):
            aflplusplus_fuzzer.fuzz('in', 'out', '/run/built_bins/target', 'in_process')

        calls = sorted(run_afl_fuzz.call_args_list, key=lambda call: call.kwargs['additional_flags'][-1])
        self.assertEqual(
            [
                ['-c', '/out/cmplog/target', '-z', '-M', 'main'],
                ['-c', '/out/cmplog/target', '-z', '-S', 'secondary1'],
                ['-c', '/out/cmplog/target', '-z', '-S', 'secondary2'],
            ],
            [call.kwargs['additional_flags'] for call in calls],
        )
        self.assertEqual({('in', 'out', '/run/built_bins/target')}, {call.args for call in calls})

    def test_workers_keep_their_outputs_apart(self) -> None:
        self.assertEqual(
            {'corpus_root': [Path('/out/default/queue')],
             'crashes_root': [Path('/out/default/crashes')],
             'hangs_root': [Path('/out/default/hangs')]},
            aflplusplus_fuzzer.get_output_paths(Path('/out'), {}),
        )
        self.assertEqual(
            [Path('/out/main/queue'), Path('/out/secondary1/queue')],
            aflplusplus_fuzzer.get_output_paths(Path('/out'), {'workers': 2})['corpus_root'],
        )
        for workers in (0, '2', True):
            with self.assertRaises(ValueError):
                aflplusplus_fuzzer.get_output_paths(Path('/out'), {'workers': workers})

    def test_stats_of_the_workers_add_up(self) -> None:
        fuzzers_root = Path(__file__).resolve().parents[1] / 'fuzzers'
        with tempfile.TemporaryDirectory() as tmp:
            trial_root = Path(tmp)
            for name, execs_done, execs_per_sec in (('main', 1000, 10.0), ('secondary1', 3000, 30.0)):
                instance_dir = trial_root / 'work' / name
                instance_dir.mkdir(parents=True)
                (instance_dir / 'fuzzer_stats').write_text(
                    f'execs_done : {execs_done}\nexecs_per_sec : {execs_per_sec}\n', encoding='utf-8'
                )

            stats = FuzzerLoader({'aflplusplus': fuzzers_root / 'aflplusplus'}).load('aflplusplus').stats(trial_root)

        self.assertEqual({'execs_done': 4000.0, 'execs_per_sec': 40.0}, stats)


if __name__ == '__main__':
    unittest.main()
