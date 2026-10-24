# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Characterization tests for crash classification and bug persistence.'''

from __future__ import annotations

import json
import os
import signal
import tempfile
import unittest

from pathlib import Path
from unittest.mock import Mock, patch

from fuzzmeter.db import DB
from fuzzmeter.fuzzers.models import OutputPaths
from fuzzmeter.repro.bugs import classify_batch_crashes, save_crash_hits
from fuzzmeter.repro.coverage_measure import CRASHES_FILE, CoverageBatch
from fuzzmeter.snapshot.coverage import process_snapshot_coverage
from fuzzmeter.snapshot.trial_snapshot import TrialCoverageSnapshot
from fuzzmeter.trial.models import TrialInstance, TrialLayout
from tests.support.dbs import seeded_run_db
from tests.support.trials import make_trial_config


class ReproBugPersistenceTest(unittest.TestCase):
    '''Verify crash classification, persisted bug metadata and hit-count behavior.'''

    def test_worker_outcomes_only_classify_reproduced_crashes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            snapshot_dir = root / 'snapshot'
            crash = snapshot_dir / 'crashes' / 'input'
            crash.parent.mkdir(parents=True)
            crash.write_bytes(b'test')
            batch = _batch(root, inputs=[crash], crash_inputs=True)
            asan = 'ERROR: AddressSanitizer: heap-buffer-overflow'
            cases = [
                (0, '', None),
                (1, 'invalid arguments', None),
                (None, '', None),  # A timeout.
                (None, asan, None),
                (-signal.SIGKILL, '', None),
                (-signal.SIGSEGV, '', 'crash|'),
                (-signal.SIGABRT, '', 'crash|'),
                (-7, '', 'crash|'),  # Linux SIGBUS, even on a macOS host.
                (-10, '', None),  # Linux SIGUSR1, not macOS SIGBUS.
                (1, asan, 'heap-buffer-overflow|'),
                (0, 'runtime error: signed integer overflow', 'signed integer overflow|'),
            ]
            for returncode, stderr, expected_key in cases:
                with self.subTest(returncode=returncode, stderr=stderr):
                    _write_crashes(batch, [{'index': 0, 'returncode': returncode, 'stdout': '', 'stderr': stderr}])
                    with self.assertLogs('fuzzmeter.repro.bugs', 'WARNING') if expected_key is None else self.assertNoLogs('fuzzmeter.repro.bugs', 'WARNING'):
                        results = classify_batch_crashes(batch=batch, snapshot_dir=snapshot_dir)
                    self.assertEqual([] if expected_key is None else [expected_key],
                                     [key for key, _, _ in results])
            self.assertEqual(
                'runtime error: signed integer overflow',
                (snapshot_dir / '.artifacts' / 'crash-repro' / 'input' / 'output.log').read_text(encoding='utf-8'),
            )

    def test_runtime_messages_name_the_abort_they_caused(self) -> None:
        abrt = '==1==ERROR: AddressSanitizer: ABRT on unknown address 0x1\n'
        cases = [
            (1, "fuzzer: /src/lib/parse.c:42: int parse(const char *): Assertion `n < 8' failed.\n" + abrt,
             "Assertion `n < 8' failed at /src/lib/parse.c:42|"),
            (-signal.SIGABRT,
             '/usr/include/c++/13/bits/stl_vector.h:1125: std::vector<int>::reference std::vector<int>::operator[]'
             "(size_type) [with _Tp = int]: Assertion '__n < this->size()' failed.\n",
             "Assertion '__n < this->size()' failed at /usr/include/c++/13/bits/stl_vector.h:1125|"),
            (1, "terminate called after throwing an instance of 'std::out_of_range'\n"
                '  what():  vector::_M_range_check: __n (which is 5) >= this->size() (which is 3)\n' + abrt,
             'uncaught exception of type std::out_of_range|'),
            (1, 'libc++abi: terminating due to uncaught exception of type std::out_of_range: vector\n' + abrt,
             'uncaught exception of type std::out_of_range|'),
            (1, 'pure virtual method called\nterminate called without an active exception\n' + abrt,
             'pure virtual method called|'),
            (1, 'terminate called without an active exception\n' + abrt, 'terminate called without an active exception|'),
            (1, abrt, 'ABRT|'),
            # A message explains only the abort that follows it.
            (1, "x.c:1: f: Assertion `0' failed.\n==1==ERROR: AddressSanitizer: heap-buffer-overflow\n",
             'heap-buffer-overflow|'),
            (-signal.SIGSEGV, "x.c:1: f: Assertion `0' failed.\n", 'crash|'),
        ]
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            snapshot_dir = root / 'snapshot'
            crash = snapshot_dir / 'crashes' / 'input'
            crash.parent.mkdir(parents=True)
            crash.write_bytes(b'test')
            batch = _batch(root, inputs=[crash], crash_inputs=True)
            for returncode, stderr, expected_key in cases:
                with self.subTest(stderr=stderr):
                    _write_crashes(batch, [{'index': 0, 'returncode': returncode, 'stdout': '', 'stderr': stderr}])
                    results = classify_batch_crashes(batch=batch, snapshot_dir=snapshot_dir)
                    self.assertEqual([expected_key], [key for key, _, _ in results])

    def test_corpus_crashes_are_kept_with_the_crashes_of_the_snapshot(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            snapshot_dir = root / 'snapshot'
            inputs = []
            for name, mtime_s in (('queue/a', 100), ('queue/b', 200)):
                inputs.append(snapshot_dir / 'corpus' / name)
                inputs[-1].parent.mkdir(parents=True, exist_ok=True)
                inputs[-1].write_bytes(name.encode())
                os.utime(inputs[-1], (mtime_s, mtime_s))
            batch = _batch(root, inputs=inputs, crash_inputs=False)
            _write_crashes(batch, [
                {'index': 0, 'returncode': -signal.SIGKILL, 'stdout': '', 'stderr': ''},
                {'index': 1, 'returncode': -signal.SIGABRT, 'stdout': '',
                 'stderr': 'ERROR: AddressSanitizer: SEGV\n    #0 0x1 in parse /src/lib/parse.c:3\n'},
            ])

            with self.assertNoLogs('fuzzmeter.repro.bugs', 'WARNING'):
                results = classify_batch_crashes(batch=batch, snapshot_dir=snapshot_dir)

            self.assertEqual([('SEGV|parse', 200)], [(key, first_seen_ts) for key, _, first_seen_ts in results])
            self.assertEqual(['queue/b'], [
                path.relative_to(snapshot_dir / 'crashes').as_posix()
                for path in (snapshot_dir / 'crashes').rglob('*')
                if path.is_file()
            ])
            self.assertEqual(200, int((snapshot_dir / 'crashes' / 'queue' / 'b').stat().st_mtime))

    def test_duplicate_bug_key_uses_earliest_reproduction_metadata_and_counts_hits(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'run.db'
            seeded_run_db(db_path)
            trial = _trial_instance(root)
            reproduced = [
                ('bug-key', {
                    'issue_type': 'late-issue', 'top_func': 'late_func',
                    'frames': ['late_func'], 'output': 'late output',
                }, 30),
                ('bug-key', {
                    'issue_type': 'early-issue', 'top_func': 'early_func',
                    'frames': ['early_func'], 'output': 'early output',
                }, 10),
            ]
            with DB.open(db_path) as db:
                save_crash_hits(db=db, run_id='run', trial=trial, snapshot_id=7, reproduced=reproduced)
            bug, hits = _bug_and_hits(db_path)

        self.assertEqual('early-issue', bug['issue_type'])
        self.assertEqual('early_func', bug['top_func'])
        self.assertEqual(['early_func'], json.loads(bug['frames_json']))
        self.assertEqual('early output', bug['output'])
        self.assertEqual(10, bug['first_seen_ts'])
        self.assertEqual(7, bug['first_seen_snapshot_id'])
        self.assertEqual(2, hits[7])

    def test_crashes_of_the_corpus_and_crash_batches_of_a_snapshot_are_combined(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            db_path = root / 'run.db'
            seeded_run_db(db_path)
            trial = _trial_instance(root)
            snapshots = []
            for snapshot_id, crash_count in ((7, 65), (9, 1)):
                snapshot_dir = root / str(snapshot_id)
                for index in range(crash_count):
                    (snapshot_dir / 'crashes').mkdir(parents=True, exist_ok=True)
                    (snapshot_dir / 'crashes' / f'{index:03d}').write_bytes(b'crash')
                (snapshot_dir / 'corpus').mkdir()
                (snapshot_dir / 'corpus' / 'input').write_bytes(b'corpus')
                snapshots.append(TrialCoverageSnapshot(
                    trial=trial, snapshot_id=snapshot_id, snapshot_dir=snapshot_dir, tick_idx=1,
                ))
            report = 'ERROR: AddressSanitizer: SEGV\n    #0 0x1 in func /src/lib.c:3\n'

            def execute(*, batches, **_):
                # Every input crashes: the replay of the corpus finds a crash that the fuzzer missed.
                for batch in batches:
                    _write_crashes(batch, [
                        {'index': index, 'returncode': -signal.SIGABRT, 'stdout': '', 'stderr': report}
                        for index in range(len(batch.inputs))
                    ])

            with patch('fuzzmeter.snapshot.coverage.bootstrap_from_seed_baseline'), \
                 patch('fuzzmeter.snapshot.coverage.execute_coverage_batches', side_effect=execute) as executed, \
                 patch('fuzzmeter.snapshot.coverage.merge_trial_coverage_outputs', return_value={}), \
                 patch('fuzzmeter.snapshot.coverage.apply_snapshot_summary'), \
                 DB.open(db_path) as db:
                process_snapshot_coverage(
                    db=db, run_dir=root / 'run', run_id='run', tick_idx=1, ts=10, jobs=2,
                    snapshots=snapshots, campaign_trials=[trial], docker_runtime=Mock(),
                    write_export=False,
                )
                db.commit()
            bug, hits = _bug_and_hits(db_path)

            self.assertEqual({7: 66, 9: 2}, hits)
            self.assertEqual('SEGV|func', bug['bug_key'])

            # The corpus and crash batches of every trial snapshot share one replay pool.
            self.assertEqual(
                [(1, False), (64, True), (1, True), (1, False), (1, True)],
                [(len(batch.inputs), batch.crash_inputs) for batch in executed.call_args.kwargs['batches']],
            )


def _bug_and_hits(db_path: Path) -> tuple[dict, dict[int, int]]:
    db = DB.open(db_path)
    try:
        bugs = db.q('SELECT * FROM bugs')
        hits = db.q('SELECT snapshot_id, hits FROM bug_hits')
    finally:
        db.close()
    return bugs[0], {int(row['snapshot_id']): int(row['hits']) for row in hits}


def _batch(root: Path, *, inputs: list[Path], crash_inputs: bool) -> CoverageBatch:
    return CoverageBatch(
        image='coverage-image',
        fuzz_target='target',
        input_mode='in_process',
        inputs=inputs,
        profdata_path=root / 'batch.profdata',
        diagnostics_dir=root / 'diagnostics',
        timeout_s=1.0,
        crash_inputs=crash_inputs,
    )


def _write_crashes(batch: CoverageBatch, crashes: list[dict]) -> None:
    (batch.diagnostics_dir / 'out').mkdir(parents=True, exist_ok=True)
    (batch.diagnostics_dir / 'out' / CRASHES_FILE).write_text(json.dumps(crashes), encoding='utf-8')


def _trial_instance(root: Path) -> TrialInstance:
    config = make_trial_config(
        fuzzer='fuzzer',
        fuzzer_impl='fuzzer',
        benchmark='bench',
        fuzz_target='target',
        fuzz_target_bin=root / 'target',
        fuzz_target_input_mode='file',
        fuzz_target_timeout=1.0,
        rep_idx=0,
        trial_key='fuzzer__bench-target__rep0',
        output_paths=OutputPaths(
            corpus_roots=(Path('queue'),),
            crashes_roots=(Path('crashes'),),
        ),
        trial_timeout=60,
        snapshot_preprocess=None,
    )
    layout = TrialLayout.from_config(trial_dir=root / 'trial', cfg=config)
    return TrialInstance(
        db_id=1,
        config=config,
        layout=layout,
        container_name='container',
        fuzzer_dirs={'fuzzer': root / 'fuzzer'},
        start_ts=0,
    )


if __name__ == '__main__':
    unittest.main()
