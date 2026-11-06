# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Exercise archived trial replay with real compression and temporary extraction.'''

from __future__ import annotations

import json
import os
import shutil
import subprocess
import tarfile
import tempfile
import unittest

from pathlib import Path
from unittest.mock import Mock, patch

from fuzzmeter.config import CampaignConfig, CampaignSettings
from fuzzmeter.db import ensure_schema, open_db
from fuzzmeter.docker import DockerRuntime
from fuzzmeter.run.runner import _run_replay_experiment
from tests.support.trials import make_trial_config


@unittest.skipUnless(shutil.which('zstd'), 'zstd is required for archive integration')
class ArchivedReplayTest(unittest.TestCase):
    def test_replay_preserves_timestamps_and_logs_until_scheduler_finishes(self) -> None:
        for fail in (False, True):
            with self.subTest(fail=fail), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                old = root / 'old'
                source = old / 'fuzz'
                queue = source / 'default/queue'
                queue.mkdir(parents=True)
                seed = queue / 'id:000000'
                seed.write_bytes(b'input')
                os.utime(seed, ns=(130_000_000_000, 130_000_000_000))
                os.utime(source, ns=(100_000_000_000, 100_000_000_000))
                (old / 'logs').mkdir()
                (old / 'logs/fuzzer.log').write_text('original fuzzer statistics\n')
                with tarfile.open(old / 'fuzz.tar', 'w', format=tarfile.PAX_FORMAT) as archive:
                    archive.add(source, arcname='fuzz')
                subprocess.run(['zstd', '-q', '-T1', str(old / 'fuzz.tar'), '-o', str(old / 'fuzz.tar.zst')], check=True)
                shutil.rmtree(source)
                run_dir = root / 'replay'
                run_dir.mkdir()
                db_path = run_dir / 'fuzzmeter.db'
                with open_db(db_path) as db:
                    ensure_schema(db)
                    db.exec('INSERT INTO runs(run_id, created_ts, config_src) VALUES(?,?,?)', ('run', 1, 'config'))
                cfg = make_trial_config(replay_dir=source)
                runtime = DockerRuntime(fuzzer_dirs={}, out_src=str(root), run_user='1:1', run_id='run',
                                        memory=None, memory_swap=None)
                scheduler = Mock()
                observed = []

                def measure(scheduler=scheduler, observed=observed, fail=fail):
                    trial = scheduler.register.call_args.args[0]
                    extracted = trial.layout.fuzz_dir.resolve()
                    observed.append(extracted)
                    self.assertEqual(b'input', (extracted / 'default/queue/id:000000').read_bytes())
                    self.assertEqual(130_000_000_000, (extracted / 'default/queue/id:000000').stat().st_mtime_ns)
                    self.assertEqual('original fuzzer statistics\n', trial.layout.fuzzer_log.read_text())
                    self.assertEqual(100, trial.start_ts)
                    timeline = json.loads((trial.layout.trial_dir / 'replay_timeline.json').read_text())
                    self.assertEqual(130_000_000_000, timeline['file_times_ns']['default/queue/id:000000'])
                    if fail:
                        raise RuntimeError('measurement failed')

                scheduler.run_loop.side_effect = measure
                scheduler.unregister.side_effect = lambda key, observed=observed: self.assertTrue(observed[0].is_dir())
                with patch('fuzzmeter.run.runner.ReplaySnapshotScheduler', return_value=scheduler), \
                     patch('fuzzmeter.run.runner.cleanup_containers'):
                    kwargs = {'db_path': db_path, 'campaign_config': CampaignConfig(settings=CampaignSettings(), cases=[]),
                              'run_dir': run_dir, 'run_id': 'run', 'docker_runtime': runtime, 'trial_configs': [cfg]}
                    if fail:
                        with self.assertRaisesRegex(RuntimeError, 'measurement failed'):
                            _run_replay_experiment(**kwargs)
                    else:
                        _run_replay_experiment(**kwargs)
                self.assertEqual(1, len(observed))
                self.assertFalse(observed[0].exists())
                self.assertTrue((old / 'fuzz.tar.zst').is_file())
                with open_db(db_path) as db:
                    self.assertEqual('failed_replay' if fail else 'done', db.q('SELECT status FROM trials')[0]['status'])
