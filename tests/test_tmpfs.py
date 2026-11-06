# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Test RAM filesystem preflight and lossless archive publication.'''

import io
import os
import shutil
import subprocess
import tarfile
import tempfile
import unittest

from pathlib import Path
from unittest.mock import Mock, patch

from fuzzmeter.trial.tmpfs import _run_command, archive_fuzz_dir, archived_fuzz_dir, preflight


class TmpfsPreflightTest(unittest.TestCase):
    def test_accepts_ram_and_rejects_stale_run(self):
        for magic in (0x01021994, 0x858458F6):
            with self.subTest(magic=magic), tempfile.TemporaryDirectory() as tmp, \
                    patch('fuzzmeter.trial.tmpfs.sys.platform', 'linux'), \
                    patch('fuzzmeter.trial.tmpfs._filesystem_type', return_value=magic), \
                    patch('fuzzmeter.trial.tmpfs.shutil.which', return_value='/bin/tool'):
                root = Path(tmp) / 'ram'
                result = preflight(root, Path(tmp) / 'run', 'id', 2, '1g')
                self.assertEqual(result, root.resolve() / 'id')
                self.assertTrue(result.is_dir())
                with self.assertRaisesRegex(ValueError, 'already exists'):
                    preflight(root, Path(tmp) / 'run', 'id', 2, '1g')

    def test_rejects_disk_and_nested_root(self):
        with tempfile.TemporaryDirectory() as tmp, patch('fuzzmeter.trial.tmpfs.sys.platform', 'linux'), \
                patch('fuzzmeter.trial.tmpfs._filesystem_type', return_value=0xEF53), \
                patch('fuzzmeter.trial.tmpfs.subprocess.check_output', return_value='ext2/ext3\n'):
            with self.assertRaisesRegex(ValueError, 'ext2/ext3'):
                preflight(Path(tmp), Path(tmp) / 'run', 'id', 1, None)
            with self.assertRaisesRegex(ValueError, 'inside'):
                preflight(Path(tmp) / 'run/ram', Path(tmp) / 'run', 'id', 1, None)
            with self.assertRaisesRegex(ValueError, 'absolute'):
                preflight(Path('relative'), Path(tmp), 'id', 1, None)

    def test_warns_on_low_space(self):
        with tempfile.TemporaryDirectory() as tmp, patch('fuzzmeter.trial.tmpfs.sys.platform', 'linux'), \
                patch('fuzzmeter.trial.tmpfs._filesystem_type', return_value=0x01021994), \
                patch('fuzzmeter.trial.tmpfs.shutil.which', return_value='/bin/tool'), \
                patch('fuzzmeter.trial.tmpfs.shutil.disk_usage', return_value=Mock(free=1)):
            with self.assertLogs('fuzzmeter.trial.tmpfs', level='WARNING'):
                preflight(Path(tmp) / 'ram', Path(tmp) / 'run', 'id', 2, '1g')

    def test_missing_tool_prevents_reservation(self):
        with tempfile.TemporaryDirectory() as tmp, patch('fuzzmeter.trial.tmpfs.sys.platform', 'linux'), \
                patch('fuzzmeter.trial.tmpfs._filesystem_type', return_value=0x01021994), \
                patch('fuzzmeter.trial.tmpfs.shutil.which', return_value=None):
            with self.assertRaisesRegex(ValueError, 'tar'):
                preflight(Path(tmp) / 'ram', Path(tmp) / 'run', 'id', 1, None)
            self.assertFalse((Path(tmp) / 'ram/id').exists())


class TmpfsArchiveTest(unittest.TestCase):
    def test_publishes_after_verification(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp).resolve()
            live = base / 'ram/id/trial/fuzz'
            live.mkdir(parents=True)
            (live / 'queue').write_text('seed')
            fuzz = base / 'trial/fuzz'
            fuzz.parent.mkdir()
            fuzz.symlink_to(live, target_is_directory=True)
            commands = []

            def run(command):
                commands.append(command)
                if '-cf' in command:
                    Path(command[command.index('-cf') + 1]).write_bytes(b'archive')
                else:
                    self.assertTrue(live.exists())
                    self.assertFalse((fuzz.parent / 'fuzz.tar.zst').exists())

            with patch('fuzzmeter.trial.tmpfs._run_command', side_effect=run), \
                    patch('fuzzmeter.trial.tmpfs.sys.platform', 'linux'):
                self.assertTrue(archive_fuzz_dir(fuzz, '2,3'))
            self.assertEqual((fuzz.parent / 'fuzz.tar.zst').read_bytes(), b'archive')
            self.assertFalse(live.exists())
            self.assertFalse(live.parent.exists())
            self.assertFalse(fuzz.is_symlink())
            self.assertIn('2,3', commands[0])
            self.assertIn('ionice', commands[0])
            self.assertIn('zstd -T1 -3', commands[0])

    def test_creation_verification_and_interruption_failures_preserve_source(self):
        for failure_at in (0, 1):
            for error in (RuntimeError('failed'), KeyboardInterrupt()):
                with self.subTest(failure_at=failure_at, error=type(error)), tempfile.TemporaryDirectory() as tmp:
                    live = Path(tmp).resolve() / 'ram/fuzz'
                    live.mkdir(parents=True)
                    (live / 'seed').write_text('data')
                    fuzz = Path(tmp) / 'fuzz'
                    fuzz.symlink_to(live, target_is_directory=True)
                    with patch('fuzzmeter.trial.tmpfs._run_command', side_effect=[None] * failure_at + [error]), \
                            self.assertLogs('fuzzmeter.trial.tmpfs', level='ERROR') as logs:
                        self.assertFalse(archive_fuzz_dir(fuzz))
                    self.assertEqual((live / 'seed').read_text(), 'data')
                    self.assertTrue(fuzz.is_symlink())
                    self.assertFalse((fuzz.parent / 'fuzz.tar.zst').exists())
                    self.assertIn(str(live), '\n'.join(logs.output))

    def test_failed_publication_preserves_source_and_old_archive(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            live = root / 'ram/trial/fuzz'
            live.mkdir(parents=True)
            (live / 'seed').write_text('data')
            fuzz = root / 'fuzz'
            fuzz.symlink_to(live, target_is_directory=True)
            (root / 'fuzz.tar.zst').write_bytes(b'previous')
            with patch('fuzzmeter.trial.tmpfs._run_command'), \
                    patch('fuzzmeter.trial.tmpfs.os.replace', side_effect=OSError('disk full')), \
                    self.assertLogs('fuzzmeter.trial.tmpfs', level='ERROR'):
                self.assertFalse(archive_fuzz_dir(fuzz))
            self.assertEqual((root / 'fuzz.tar.zst').read_bytes(), b'previous')
            self.assertEqual((live / 'seed').read_text(), 'data')
            self.assertTrue(fuzz.is_symlink())
            self.assertEqual(list(root.glob('.fuzz.*')), [])

    def test_interruption_kills_command_group_before_returning(self):
        proc = Mock(pid=123, returncode=None)
        proc.communicate.side_effect = KeyboardInterrupt()
        proc.poll.return_value = None
        with patch('fuzzmeter.trial.tmpfs.subprocess.Popen') as popen, \
                patch('fuzzmeter.trial.tmpfs.os.killpg') as killpg:
            popen.return_value.__enter__.return_value = proc
            with self.assertRaises(KeyboardInterrupt):
                _run_command(['tar'])
            killpg.assert_called_once()
            proc.wait.assert_called_once()

    @unittest.skipUnless(shutil.which('zstd') and shutil.which('tar'), 'tar and zstd required')
    def test_real_extraction_restores_mtime_and_cleans_temporary_directory(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            live = root / 'ram/id/trial/fuzz'
            live.mkdir(parents=True)
            (live / 'seed').write_bytes(b'contents\0')
            os.utime(live, (1234567890, 1234567890))
            fuzz = root / 'trial/fuzz'
            fuzz.parent.mkdir()
            fuzz.symlink_to(live, target_is_directory=True)
            raw = io.BytesIO()
            with tarfile.open(fileobj=raw, mode='w') as archive:
                archive.add(live, arcname='fuzz')
            (fuzz.parent / 'fuzz.tar.zst').write_bytes(
                subprocess.check_output(['zstd', '-c'], input=raw.getvalue()))
            fuzz.unlink()
            with archived_fuzz_dir(fuzz.parent / 'work', root / 'tmp') as result:
                self.assertEqual((result / 'seed').read_bytes(), b'contents\0')
                self.assertEqual(int(result.stat().st_mtime), 1234567890)
            self.assertFalse(result.exists())
            self.assertEqual(list((root / 'tmp').iterdir()), [])

    @unittest.skipUnless(shutil.which('zstd'), 'zstd required')
    def test_extraction_rejects_archive_path_traversal(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            raw = io.BytesIO()
            with tarfile.open(fileobj=raw, mode='w') as archive:
                member = tarfile.TarInfo('../escaped')
                member.size = 1
                archive.addfile(member, io.BytesIO(b'x'))
            compressed = subprocess.check_output(['zstd', '-c'], input=raw.getvalue())
            (root / 'fuzz.tar.zst').write_bytes(compressed)
            with self.assertRaises(tarfile.FilterError):
                with archived_fuzz_dir(root / 'fuzz', root / 'tmp'):
                    pass
            self.assertFalse((root / 'tmp/escaped').exists())

    def test_live_directory_needs_no_extraction(self):
        with tempfile.TemporaryDirectory() as tmp:
            with archived_fuzz_dir(Path(tmp), Path(tmp) / 'unused') as result:
                self.assertEqual(result, Path(tmp))
                self.assertFalse((Path(tmp) / 'unused').exists())

    def test_missing_archive_has_clear_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaisesRegex(FileNotFoundError, 'fuzz.tar.zst'):
                with archived_fuzz_dir(Path(tmp) / 'fuzz', Path(tmp) / 'tmp'):
                    pass
