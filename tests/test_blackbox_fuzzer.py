# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Tests for running blackbox-generated inputs on a target.'''

from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
import unittest

from pathlib import Path
from typing import Any
from unittest.mock import patch

from fuzzers.blackbox.run import fuzz as blackbox_fuzzer
from fuzzers.blackbox.run.fuzz import BlackBoxFuzzer

# Merges its input directory as libFuzzer does: lists the inputs in the merge control file and
# writes STARTED before running an input and FT with its features (its bytes) after it, goes on
# from the control file of a merge that was killed, and writes the artifact of a crash or of a
# hang instead of FT. It gets stuck on an input that libFuzzer could not stop.
FAKE_LIBFUZZER_MERGE = '''
import hashlib, os, sys, time
flags = dict(arg[1:].split('=', 1) for arg in sys.argv[1:] if arg.startswith('-') and '=' in arg)
control_path = flags['merge_control_file']
input_dir = [arg for arg in sys.argv[1:] if not arg.startswith('-')][1]
if os.path.exists(control_path):
    lines = open(control_path).read().splitlines()
    files = lines[2:2 + int(lines[0])]
    first = sum(line.startswith('STARTED') for line in lines)
else:
    files = sorted((os.path.join(root, name) for root, _, names in os.walk(input_dir) for name in names),
                   key=os.path.getsize)
    open(control_path, 'w').write(f'{len(files)}\\n0\\n' + ''.join(f'{name}\\n' for name in files))
    first = 0
with open(control_path, 'a') as control:
    for index in range(first, len(files)):
        content = open(files[index], 'rb').read()
        control.write(f'STARTED {index} {len(content)}\\n')
        control.flush()
        if content == b'stuck':
            time.sleep(60)
        if content in (b'crash', b'hang'):
            kind = 'crash' if content == b'crash' else 'timeout'
            open(flags['artifact_prefix'] + kind + '-' + hashlib.sha1(content).hexdigest(), 'wb').write(content)
            continue
        control.write(f'FT {index} ' + ' '.join(str(byte) for byte in sorted(set(content))) + '\\n')
'''

# Calls abort on a crash and loops on a hang; any other input covers the branches of its first two bytes.
LIBFUZZER_TARGET = r'''
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  if (size == 5 && memcmp(data, "crash", 5) == 0) abort();
  if (size == 4 && memcmp(data, "hang", 4) == 0) for (;;) {}
  if (size > 0 && data[0] == 'a') return size > 1 && data[1] == 'b' ? 1 : 2;
  if (size > 0 && data[0] == 'x') return 3;
  return 0;
}
'''


class BlackBoxFuzzerTest(unittest.TestCase):
    '''Verify how the inputs of a blackbox fuzzer run and which of them the corpus keeps.'''

    def test_libfuzzer_target_keeps_the_inputs_with_new_features(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = root / 'target.py'
            target.write_text(FAKE_LIBFUZZER_MERGE, encoding='utf-8')
            fuzzer = self._libfuzzer_fuzzer(root, [sys.executable, str(target), '@@'])
            fuzzer.features = {ord('a')}
            inputs = self._write_inputs(root / 'batch', {'a': 'aa', 'b': 'ab', 'c': 'ba', 'd': 'crash', 'e': 'hang'})

            fuzzer._run_inputs(inputs)
            corpus = sorted(path.name for path in fuzzer.corpus_dir.iterdir())
            crashes = sorted(path.name for path in fuzzer.crashes_dir.iterdir())
            hangs = sorted(path.name for path in fuzzer.hangs_dir.iterdir())

        # 'aa' covers nothing new; 'ab' and 'ba' cover the same features, so either may run first.
        self.assertEqual(1, len(corpus))
        self.assertIn(corpus[0], ('id:000000,b', 'id:000000,c'))
        self.assertEqual((['d'], ['e']), (crashes, hangs))
        self.assertEqual((5, 1, 1), (fuzzer.executed, fuzzer.crashes, fuzzer.hangs))

    def test_libfuzzer_merge_goes_on_after_the_input_it_was_killed_on(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = root / 'target.py'
            target.write_text(FAKE_LIBFUZZER_MERGE, encoding='utf-8')
            fuzzer = self._libfuzzer_fuzzer(root, [sys.executable, str(target), '@@'], target_timeout_s=0.25)
            inputs = self._write_inputs(root / 'batch', {'a': 'ab', 'b': 'stuck', 'c': 'longer input'})

            with patch.object(blackbox_fuzzer, 'MERGE_SLACK_S', 0):
                fuzzer._run_inputs(inputs)
            corpus = sorted(path.name for path in fuzzer.corpus_dir.iterdir())
            hangs = sorted(path.name for path in fuzzer.hangs_dir.iterdir())

        self.assertEqual(['id:000000,a', 'id:000001,c'], corpus)
        self.assertEqual(['b'], hangs)
        self.assertEqual((3, 1), (fuzzer.executed, fuzzer.hangs))

    def test_libfuzzer_merge_is_killed_on_a_stuck_input_however_large_its_batch(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = root / 'target.py'
            target.write_text(FAKE_LIBFUZZER_MERGE, encoding='utf-8')
            fuzzer = self._libfuzzer_fuzzer(root, [sys.executable, str(target), '@@'], target_timeout_s=0.25)
            # Twice the timeout of every input of the batch is longer than the stuck input sleeps.
            inputs = self._write_inputs(root / 'batch', {
                'stuck': 'stuck', **{f'in{index:03d}': f'input {index:03d}' for index in range(300)},
            })

            with patch.object(blackbox_fuzzer, 'MERGE_SLACK_S', 0), patch.object(blackbox_fuzzer, 'MERGE_POLL_S', 0.05):
                fuzzer._run_inputs(inputs)
            hangs = sorted(path.name for path in fuzzer.hangs_dir.iterdir())

        self.assertEqual(['stuck'], hangs)
        self.assertEqual((301, 1), (fuzzer.executed, fuzzer.hangs))

    @unittest.skipUnless(shutil.which('clang'), 'needs clang with libFuzzer')
    def test_libfuzzer_target_merge(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            (root / 'target.c').write_text(LIBFUZZER_TARGET, encoding='utf-8')
            build = subprocess.run(['clang', '-fsanitize=fuzzer', str(root / 'target.c'), '-o', str(root / 'target')],
                                   capture_output=True, check=False)
            if build.returncode:
                self.skipTest(f'clang cannot build a libFuzzer target: {build.stderr.decode()}')
            fuzzer = self._libfuzzer_fuzzer(root, [str(root / 'target'), '@@'], target_timeout_s=1)
            inputs = self._write_inputs(root / 'batch', {
                'a1': 'a', 'a2': 'a', 'ab': 'ab', 'x': 'x', 'zz': 'zz', 'crash': 'crash', 'hang': 'hang',
            })

            fuzzer._run_inputs(inputs)
            corpus = sorted(path.read_text(encoding='utf-8') for path in fuzzer.corpus_dir.iterdir())
            crashes = sorted(path.name for path in fuzzer.crashes_dir.iterdir())
            hangs = sorted(path.name for path in fuzzer.hangs_dir.iterdir())

        self.assertEqual(['a', 'ab', 'x', 'zz'], corpus)
        self.assertEqual((['crash'], ['hang']), (crashes, hangs))
        self.assertEqual(7, fuzzer.executed)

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

    def test_libfuzzer_target_needs_its_corpus_directories_as_an_argument_of_their_own(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir, self.assertRaises(ValueError):
            self._libfuzzer_fuzzer(Path(tmp_dir), ['target', '--corpus=@@'])

    def test_input_mode_of_the_fuzz_target_decides_how_the_target_runs(self) -> None:
        for input_mode, command in (
            ('in_process', ['target', '@@']),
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

    @staticmethod
    def _libfuzzer_fuzzer(root: Path, target_command: list[str], target_timeout_s: float | None = None) -> BlackBoxFuzzer:
        return BlackBoxFuzzer(
            generator_command=['true'],
            input_corpus=str(root / 'in'),
            input_mode='in_process',
            output_corpus=str(root / 'out'),
            target_command=target_command,
            batch_size=1,
            target_timeout_s=target_timeout_s,
        )

    @staticmethod
    def _write_inputs(input_dir: Path, inputs: dict[str, str]) -> Path:
        input_dir.mkdir(parents=True)
        for name, content in inputs.items():
            (input_dir / name).write_text(content, encoding='utf-8')
        return input_dir


if __name__ == '__main__':
    unittest.main()
