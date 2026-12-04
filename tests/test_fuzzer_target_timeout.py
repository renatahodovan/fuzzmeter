# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Unit tests for forwarding target timeouts into live fuzzer adapters.'''

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch

from fuzzers.afl.run import fuzz as afl_fuzzer
from fuzzers.blackbox.run import fuzz as blackbox_fuzzer
from fuzzers.libfuzzer.run import fuzz as libfuzzer_fuzzer


class FuzzerTargetTimeoutTest(unittest.TestCase):
    '''Verify live fuzzer commands use the FuzzMeter target timeout.'''

    def test_blackbox_uses_fuzz_target_timeout_env(self) -> None:
        with patch.dict(
            'os.environ',
            {
                'FM_FUZZ_TARGET_TIMEOUT': '2.5',
                'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({'generator': {'command': ['gen']}}),
            },
            clear=True,
        ), patch.object(blackbox_fuzzer, 'BlackBoxFuzzer') as fuzzer_cls:
            blackbox_fuzzer.fuzz_blackbox(
                input_corpus='in',
                output_corpus='out',
                target_binary='target',
                input_mode='file',
            )

        self.assertEqual(2.5, fuzzer_cls.call_args.kwargs['target_timeout_s'])

    def test_libfuzzer_adds_target_timeout_flag_from_env(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = root / 'target'
            target.write_text('', encoding='utf-8')
            with patch.dict(
                'os.environ',
                {
                    'FUZZER': 'libfuzzer',
                    'FM_FUZZ_TARGET_TIMEOUT': '2.2',
                    'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({'args': []}),
                },
                clear=True,
            ), patch.object(libfuzzer_fuzzer, '_run_command') as check_output:
                libfuzzer_fuzzer.run_fuzzer(str(root / 'in'), str(root / 'out'), str(target))

        command = check_output.call_args.args[0]
        self.assertIn('-timeout=3', command)

    def test_libfuzzer_keeps_explicit_timeout_flag(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = root / 'target'
            target.write_text('', encoding='utf-8')
            with patch.dict(
                'os.environ',
                {
                    'FUZZER': 'libfuzzer',
                    'FM_FUZZ_TARGET_TIMEOUT': '2.2',
                    'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({'args': ['-timeout=9']}),
                },
                clear=True,
            ), patch.object(libfuzzer_fuzzer, '_run_command') as check_output:
                libfuzzer_fuzzer.run_fuzzer(str(root / 'in'), str(root / 'out'), str(target))

        command = check_output.call_args.args[0]
        self.assertIn('-timeout=9', command)
        self.assertNotIn('-timeout=3', command)

    def test_libfuzzer_puts_campaign_flags_in_front_of_the_mutator_flags(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = root / 'target'
            target.write_text('', encoding='utf-8')
            for args, expected in (
                (['-mutate_depth=15', '-ignore_remaining_args=1', '-max_depth=25'],
                 ['-mutate_depth=15', '-mutate_depth=5', '-max_len=0', '-ignore_remaining_args=1', '-max_depth=25']),
                (['-mutate_depth=15'], ['-mutate_depth=15', '-mutate_depth=5', '-max_len=0']),
            ):
                with self.subTest(args=args), patch.dict(
                    'os.environ',
                    {
                        'FUZZER': 'libfuzzer',
                        'FM_FUZZ_TARGET_TIMEOUT': '1',
                        'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({'args': args}),
                        'FM_LIBFUZZER_FLAGS': '-mutate_depth=5 -max_len=0',
                    },
                    clear=True,
                ), patch.object(libfuzzer_fuzzer, '_run_command') as check_output:
                    libfuzzer_fuzzer.run_fuzzer(str(root / 'in'), str(root / 'out'), str(target))

                command = check_output.call_args.args[0]
                self.assertEqual(command[-len(expected):], expected)

    def test_afl_adds_target_timeout_in_milliseconds(self) -> None:
        with patch.dict(
            'os.environ',
            {
                'FUZZER': 'afl',
                'FM_FUZZ_TARGET_TIMEOUT': '2.5',
                'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({}),
            },
            clear=True,
        ), patch('fuzzers.afl.run.fuzz.subprocess.run') as run:
            afl_fuzzer.run_afl_fuzz('in', 'out', 'target')

        command = run.call_args.args[0]
        timeout_index = command.index('-t')
        self.assertEqual('2500', command[timeout_index + 1])

    def test_afl_keeps_explicit_timeout_flag(self) -> None:
        with patch.dict(
            'os.environ',
            {
                'FUZZER': 'afl',
                'FM_FUZZ_TARGET_TIMEOUT': '2.5',
                'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({}),
            },
            clear=True,
        ), patch('fuzzers.afl.run.fuzz.subprocess.run') as run:
            afl_fuzzer.run_afl_fuzz('in', 'out', 'target', additional_flags=['-t', '777'])

        command = run.call_args.args[0]
        self.assertEqual(1, command.count('-t'))
        self.assertEqual('777', command[command.index('-t') + 1])

    def test_afl_hides_both_output_streams_when_requested(self) -> None:
        with patch.dict(
            'os.environ',
            {
                'FUZZER': 'afl',
                'FM_FUZZER_RUNTIME_CONFIG_JSON': json.dumps({}),
            },
            clear=True,
        ), patch('fuzzers.afl.run.fuzz.subprocess.run') as run:
            afl_fuzzer.run_afl_fuzz('in', 'out', 'target', hide_output=True)

        self.assertEqual(subprocess.DEVNULL, run.call_args.kwargs['stdout'])
        self.assertEqual(subprocess.DEVNULL, run.call_args.kwargs['stderr'])
        self.assertFalse(run.call_args.kwargs['check'])


class LibFuzzerWatchdogTest(unittest.TestCase):
    '''Verify hung fork-mode children are killed and healthy runs are untouched.'''

    def _script(self, root: Path, body: str) -> str:
        script = root / 'fakefuzz.py'
        script.write_text(f'#!{sys.executable}\n{body}', encoding='utf-8')
        script.chmod(0o755)
        return str(script)

    @unittest.skipUnless(os.path.isdir('/proc'), 'the watchdog finds the children in /proc, which only Linux has')
    def test_hung_child_is_killed_and_run_finishes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            marker = root / 'child_pid'
            # The parent starts a child of the same executable that ignores
            # everything and sleeps, as a deadlocked signal handler would.
            body = (
                'import os, signal, sys, time\n'
                'if len(sys.argv) > 1 and sys.argv[1] == "child":\n'
                '    signal.pthread_sigmask(signal.SIG_BLOCK, [signal.SIGTERM, signal.SIGINT])\n'
                f'    open({str(marker)!r}, "w").write(str(os.getpid()))\n'
                '    signal.pause()\n'
                'pid = os.fork()\n'
                'if pid == 0:\n'
                '    os.execv(sys.argv[0], [sys.argv[0], "child"])\n'
                'os.waitpid(pid, 0)\n'
                'sys.exit(77)\n'
            )
            fake = self._script(root, body)
            with patch.object(libfuzzer_fuzzer, 'WATCHDOG_POLL_S', 0.05):
                libfuzzer_fuzzer._run_command([fake], idle_limit_s=0.5)
            pid = int(marker.read_text())
            with self.assertRaises(ProcessLookupError):
                os.kill(pid, 0)

    def test_failing_run_without_kills_raises(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            fake = self._script(Path(tmp_dir), 'import sys\nsys.exit(3)\n')
            with self.assertRaises(subprocess.CalledProcessError):
                libfuzzer_fuzzer._run_command([fake], idle_limit_s=30)

    def test_busy_child_is_not_killed(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            body = (
                'import os, sys, time\n'
                'if len(sys.argv) > 1 and sys.argv[1] == "child":\n'
                '    end = time.time() + 1.5\n'
                '    while time.time() < end:\n'
                '        pass\n'
                '    sys.exit(0)\n'
                'pid = os.fork()\n'
                'if pid == 0:\n'
                '    os.execv(sys.argv[0], [sys.argv[0], "child"])\n'
                '_, status = os.waitpid(pid, 0)\n'
                'sys.exit(os.waitstatus_to_exitcode(status))\n'
            )
            fake = self._script(Path(tmp_dir), body)
            with patch.object(libfuzzer_fuzzer, 'WATCHDOG_POLL_S', 0.05):
                libfuzzer_fuzzer._run_command([fake], idle_limit_s=0.5)

    def test_idle_limit_follows_timeout_flag(self) -> None:
        self.assertEqual(30.0, libfuzzer_fuzzer._idle_limit_s(['-timeout=1']))
        self.assertEqual(60.0, libfuzzer_fuzzer._idle_limit_s(['-timeout=6']))


if __name__ == '__main__':
    unittest.main()
