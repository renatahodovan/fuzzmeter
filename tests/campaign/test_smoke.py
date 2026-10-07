# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Fuzz every fuzzer x fuzz target pair of the campaign config for a few minutes, one campaign per pair.

A pair passes if its trial ran until the deadline without an error, the run did not get stuck, and the
measurements a report reads are all there. One repetition gives no statistics, so those are not checked.
'''

from __future__ import annotations

import faulthandler
import json
import os
import signal
import subprocess
import threading
import time

from dataclasses import replace
from pathlib import Path

import pytest

from fuzzmeter.config import CampaignCase, CampaignConfig
from fuzzmeter.db import open_db
from fuzzmeter.db.snapshot import SEED_BASELINE_IDX
from fuzzmeter.reporting import build_payload
from fuzzmeter.run.runner import run_experiment

TIME_SECONDS = 300
SNAPSHOT_EVERY_SECONDS = 150
# One trial and one snapshot job per pair; pytest-xdist runs the pairs side by side.
PARALLEL_JOBS = 2
# Building the images is the job of test_build, so the preparation of a run only rebuilds them on a cache miss.
PREPARATION_SECONDS = 3600
# The final tick replays and merges the corpus of one trial of TIME_SECONDS.
FINAL_TICK_SECONDS = 600


def _watch(out_root: Path, done: threading.Event, stuck: threading.Event) -> None:
    '''Stop a run that outlives its deadline the way a SIGTERM stops `fuzzmeter run`.

    The stacks of the threads go to stderr first, to show where the run got stuck. A second SIGTERM
    makes the shutdown exit the process if the first one does not end the run either.
    '''
    deadline = time.time() + PREPARATION_SECONDS
    trial_started = False
    while not done.wait(5):
        if not trial_started and any(out_root.glob('*/trials/*')):
            trial_started = True
            deadline = time.time() + TIME_SECONDS + FINAL_TICK_SECONDS
        if time.time() > deadline:
            stuck.set()
            faulthandler.dump_traceback(all_threads=True)
            os.kill(os.getpid(), signal.SIGTERM)
            if not done.wait(FINAL_TICK_SECONDS):
                os.kill(os.getpid(), signal.SIGTERM)
            return


def test_smoke(
    campaign_config_path: Path,
    campaign_config: CampaignConfig,
    case: CampaignCase,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    # `fuzzmeter run` sets it for the hooks and the containers.
    monkeypatch.setenv('FM_LOG_LEVEL', 'INFO')
    pair_config = replace(
        campaign_config,
        cases=[case],
        settings=replace(
            campaign_config.settings,
            repetitions=1,
            time_seconds=TIME_SECONDS,
            snapshot_every_seconds=SNAPSHOT_EVERY_SECONDS,
            parallel_jobs=PARALLEL_JOBS,
            snapshot_jobs=1,
        ),
    )
    done = threading.Event()
    stuck = threading.Event()
    threading.Thread(target=_watch, args=(tmp_path, done, stuck), daemon=True).start()
    try:
        # The run stores the text of the whole campaign config; what it ran is in its benchmark_config.json.
        run_dir = run_experiment(pair_config, out_root=tmp_path, config_src=campaign_config_path.read_text(encoding='utf-8'))
    except SystemExit:
        if stuck.is_set():
            pytest.fail('The run got stuck; the stacks of its threads are in the captured stderr.')
        raise
    finally:
        done.set()

    with open_db(run_dir / 'fuzzmeter.db') as db:
        run = db.q1('SELECT run_id FROM runs')
        trials = db.q('SELECT status FROM trials')
        ticks = db.q('SELECT idx, status, error FROM snapshot_ticks ORDER BY idx')
        snapshots = db.q('SELECT * FROM snapshots ORDER BY idx')
        agg_snapshots = {row['idx']: row for row in db.q('SELECT * FROM agg_snapshots')}
        metadata = db.q('SELECT fuzzer FROM metadata')
        telemetry = db.q('SELECT idx FROM resource_telemetry')
    assert run is not None

    assert [trial['status'] for trial in trials] == ['done']
    # One periodic tick halfway through the trial, and the final tick after it.
    assert [(tick['status'], tick['error']) for tick in ticks] == [('completed', None)] * 2
    assert [snapshot['idx'] for snapshot in snapshots] == [tick['idx'] for tick in ticks]

    assert ticks[-1]['idx'] in agg_snapshots
    measured = [*snapshots, agg_snapshots[ticks[-1]['idx']]]
    seed_corpus = run_dir / 'seed_corpora' / case.seed_dir_name / 'corpus'
    if case.fuzzer.runs_seeds and any(seed_corpus.glob('*')):
        assert SEED_BASELINE_IDX in agg_snapshots
        measured.append(agg_snapshots[SEED_BASELINE_IDX])
    for row in measured:
        assert all(row[f'cov_{metric}_covered'] is not None for metric in ('lines', 'branches', 'regions', 'functions'))
        assert row['cov_lines_covered'] > 0
        assert json.loads(row['measurement_provenance_json'])['validity']['status'] == 'valid'

    assert snapshots[-1]['corpus_files'] > 0
    # Not every fuzzer reports its executions, but one that does has to report them at every tick.
    execs = [snapshot['execs_done'] for snapshot in snapshots]
    if any(value is not None for value in execs):
        assert None not in execs
        assert 0 < execs[0] <= execs[-1]

    assert len(metadata) == 1
    assert telemetry

    leftovers = subprocess.run(
        ['docker', 'ps', '-aq', '--filter', f'label=fuzzmeter.run={run["run_id"]}'],
        capture_output=True,
        text=True,
        check=True,
    ).stdout.split()
    assert not leftovers

    assert build_payload(run_dir)['targets']
