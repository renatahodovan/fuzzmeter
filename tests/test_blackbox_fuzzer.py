# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Tests for running blackbox-generated inputs on a target.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path
from typing import Any
from unittest.mock import patch

from fuzzers.blackbox.run import fuzz as blackbox_fuzzer
from fuzzers.blackbox.run.fuzz import BlackBoxFuzzer


class BlackBoxFuzzerTest(unittest.TestCase):
    '''Verify how a blackbox fuzzer runs its inputs and its target.'''

    def test_seeds_run_before_the_generated_inputs(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            seeds = root / 'in'
            (seeds / 'nested').mkdir(parents=True)
            (seeds / 'a').write_text('seed a', encoding='utf-8')
            (seeds / 'nested' / 'b').write_text('seed b', encoding='utf-8')
            fuzzer = BlackBoxFuzzer(
                generator_command=['sh', '-c', 'echo generated > {batch_dir}/test'],
                input_corpus=str(seeds),
                input_mode='file',
                output_corpus=str(root / 'out'),
                target_command=['true'],
                batch_size=1,
            )
            ran = []

            def run_target(path: Path) -> None:
                ran.append(path.read_text(encoding='utf-8').strip())
                if ran[-1] == 'generated':
                    raise KeyboardInterrupt

            with patch.object(fuzzer, '_run_target', side_effect=run_target), self.assertRaises(KeyboardInterrupt):
                fuzzer.run()
            corpus = sorted(path.name for path in fuzzer.corpus_dir.iterdir())

        self.assertEqual(['seed a', 'seed b', 'generated'], ran)
        # The corpus keeps the names of the seeds and of the generated inputs after its ids.
        self.assertEqual(['id:000000,a', 'id:000001,b', 'id:000002,test'], corpus)

    def test_corpus_names_keep_within_the_length_limit(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            fuzzer = BlackBoxFuzzer(
                generator_command=['true'],
                input_corpus=str(Path(tmp_dir) / 'in'),
                input_mode='file',
                output_corpus=str(Path(tmp_dir) / 'out'),
                target_command=['true'],
                batch_size=1,
            )
            name = fuzzer._next_corpus_path('\u00e9' * 200).name

        self.assertEqual(255, len(name.encode('utf-8', 'surrogateescape')))
        self.assertTrue(name.startswith('id:000000,\u00e9'))

    def test_input_mode_of_the_fuzz_target_decides_how_the_target_runs(self) -> None:
        for input_mode, command in (
            ('in_process', ['target', '-runs=1', '@@']),
            ('file', ['target']),
            ('stdin', ['target']),
        ):
            with self.subTest(input_mode=input_mode):
                self.assertEqual(command, self._fuzz_blackbox(input_mode, {}).call_args.kwargs['target_command'])

    @staticmethod
    def _fuzz_blackbox(input_mode: str, target_config: dict) -> Any:
        config = {'runtime': {'generator': {'command': ['generate']}, 'target': target_config}}
        with patch.object(blackbox_fuzzer.utils, 'get_fuzzer_config', return_value=config), \
                patch.object(blackbox_fuzzer, 'BlackBoxFuzzer') as fuzzer_class:
            blackbox_fuzzer.fuzz_blackbox(input_corpus='in', output_corpus='out', target_binary='target', input_mode=input_mode)
        return fuzzer_class


if __name__ == '__main__':
    unittest.main()
