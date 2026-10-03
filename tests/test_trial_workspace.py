# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Unit tests for trial workspace seed corpus handling.'''

from __future__ import annotations

import tempfile
import unittest
import zipfile

from pathlib import Path
from unittest.mock import patch

from fuzzmeter.docker import DockerImagePathMissingError
from fuzzmeter.trial import workspace
from tests.support.trials import make_campaign_case, make_trial_config


class _SeedDocker:
    def __init__(self) -> None:
        self.probed: list[str] = []

    def copy_from_image(self, *, image: str, src_path: str, dst_path: str | Path) -> None:
        self.probed.append(src_path)
        if src_path != '/out/sqlite_seed_corpus.zip':
            raise DockerImagePathMissingError(f'Docker image path is missing in {image}: {src_path}')
        with zipfile.ZipFile(dst_path, 'w') as archive:
            archive.writestr('seed.sql', 'select 1;\n')


class TrialWorkspaceTest(unittest.TestCase):
    '''Verify seed corpus extraction from runner images.'''

    def test_tmpfs_workspace_keeps_logs_on_disk(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            cfg = make_trial_config()
            layout, _ = workspace.prepare_live_workspace(run_dir=root / 'run', cfg=cfg, tmpfs_run_dir=root / 'ram')
            self.assertTrue(layout.fuzz_dir.is_symlink())
            self.assertEqual(root / 'ram' / cfg.trial_key / 'fuzz', layout.fuzz_dir.resolve())
            self.assertEqual('work', layout.fuzz_dir.name)
            self.assertTrue(all(path.is_dir() for path in layout.corpus_dirs))
            self.assertTrue(layout.fuzzer_log.is_file())
            self.assertFalse(layout.logs_dir.is_symlink())

    def test_disk_workspace_retains_work_layout(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            layout, _ = workspace.prepare_live_workspace(run_dir=Path(tmp), cfg=make_trial_config())
            self.assertEqual('work', layout.fuzz_dir.name)
            self.assertFalse(layout.fuzz_dir.is_symlink())

    def test_seed_corpus_uses_fuzz_target_out_archive(self) -> None:
        '''Seed zips are looked up by fuzz target name in /out.'''
        docker = _SeedDocker()
        with tempfile.TemporaryDirectory() as tmp_dir:
            with patch('fuzzmeter.trial.workspace.DockerClient', return_value=docker):
                seed_root = workspace.extract_seed_corpus_from_image(
                    case=make_campaign_case(fuzzer='grafl', benchmark='sqlite3', fuzz_target='sqlite'),
                    out_dir=Path(tmp_dir),
                )

            self.assertEqual(['/out/sqlite_seed_corpus.zip'], docker.probed)
            self.assertIsNotNone(seed_root)
            assert seed_root is not None
            self.assertEqual('select 1;\n', (seed_root / 'seed.sql').read_text(encoding='utf-8'))

    def test_missing_seed_corpus_starts_empty(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            with patch('fuzzmeter.trial.workspace.DockerClient', return_value=_SeedDocker()):
                seed_root = workspace.extract_seed_corpus_from_image(
                    case=make_campaign_case(fuzzer='grafl', benchmark='re2', fuzz_target='re2_fuzzer'),
                    out_dir=Path(tmp_dir),
                )

            self.assertIsNone(seed_root)

    def test_live_workspace_copies_the_trial_dictionary(self) -> None:
        '''The dictionary of a trial is copied into its trial directory, where the container sees it.'''
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            dictionary = root / 'target.dict'
            dictionary.write_text('"token"\n', encoding='utf-8')

            layout, _ = workspace.prepare_live_workspace(run_dir=root / 'run', cfg=make_trial_config(dictionary=dictionary))
            without, _ = workspace.prepare_live_workspace(run_dir=root / 'other', cfg=make_trial_config())

            self.assertEqual('"token"\n', (layout.trial_dir / 'dictionary.dict').read_text(encoding='utf-8'))
            self.assertFalse((without.trial_dir / 'dictionary.dict').exists())


if __name__ == '__main__':
    unittest.main()
