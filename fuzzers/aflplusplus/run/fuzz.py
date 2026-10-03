from __future__ import annotations

import concurrent.futures as cf
import os

from pathlib import Path
from typing import Any, Dict

from fuzzers.afl.run import fuzz as afl_fuzzer
from fuzzers.aflplusplus.common import get_cmplog_build_directory
from fuzzmeter.resources.instrumentation import utils

# Optional benchmark metadata is exposed to fuzzer builds via FM_BENCHMARK_YAML.
# Copyright 2020 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
'''Integration code for AFLplusplus fuzzer.'''

# Optional benchmark metadata is exposed to fuzzer builds via FM_BENCHMARK_YAML.


# pylint: disable=too-many-arguments
def fuzz(input_corpus,
         output_corpus,
         target_binary,
         input_mode: str,
         flags=(),
         skip=False,
         no_cmplog=False,
         cwd=None):  # pylint: disable=too-many-arguments
    """Run fuzzer."""
    # The target binary is a copy taken out of the runner image, whose /out still holds what the
    # build put next to it, the CmpLog build among them.
    target_binary_directory = '/out'
    cmplog_target_binary_directory = (
        get_cmplog_build_directory(target_binary_directory))
    target_binary_name = os.path.basename(target_binary)
    cmplog_target_binary = os.path.join(cmplog_target_binary_directory,
                                        target_binary_name)

    afl_fuzzer.prepare_fuzz_environment(input_corpus)
    # decomment this to enable libdislocator.
    # os.environ['AFL_ALIGNED_ALLOC'] = '1' # align malloc to max_align_t
    # os.environ['AFL_PRELOAD'] = '/afl/libdislocator.so'
    # os.environ['AFL_DEBUG'] = '1'
    # os.environ['AFL_DEBUG_CHILD'] = '1'

    flags = list(flags)

    # The dictionary that the dict2file build mode collected from the target's comparisons.
    autodict = os.path.join(target_binary_directory, 'afl++.dict')
    if os.path.exists(autodict):
        flags += ['-x', autodict]

    # Move the following to skip for upcoming _double tests:
    if os.path.exists(cmplog_target_binary) and no_cmplog is False:
        flags += ['-c', cmplog_target_binary]

    utils.apply_configured_env(utils.get_runtime_env())

    # if not skip:
    #     if 'ADDITIONAL_ARGS' in os.environ:
    #         flags += os.environ['ADDITIONAL_ARGS'].split(' ')

    instances = _instance_names(utils.get_fuzzer_config_value('runtime', 'workers', default=1))
    if len(instances) == 1:
        afl_fuzzer.run_afl_fuzz(input_corpus,
                                output_corpus,
                                target_binary,
                                input_mode=input_mode,
                                additional_flags=flags,
                                cwd=cwd)
        return

    # The instances run with the very same flags, only one of them as the main that the others
    # sync with. run_afl_fuzz leaves -z out beside -M and -S, which only the original AFL needs.
    with cf.ThreadPoolExecutor(max_workers=len(instances)) as executor:
        futures = [
            executor.submit(afl_fuzzer.run_afl_fuzz,
                            input_corpus,
                            output_corpus,
                            target_binary,
                            input_mode=input_mode,
                            additional_flags=[*flags, '-z', '-M' if index == 0 else '-S', name],
                            cwd=cwd)
            for index, name in enumerate(instances)
        ]
        for future in futures:
            future.result()


def get_output_paths(live_out: Path, runtime_config: dict[str, Any]) -> Dict[str, Any]:
    p = Path(live_out)
    # Every AFL++ instance writes into out_dir/<instance>/{queue,crashes,hangs}
    instances = _instance_names(runtime_config.get('workers', 1))
    return {
        'corpus_root': [p / name / 'queue' for name in instances],
        'crashes_root': [p / name / 'crashes' for name in instances],
        'hangs_root': [p / name / 'hangs' for name in instances],
    }


def get_stats(trial_root: Path) -> list[Dict[str, Any]]:
    return [_final_stats(instance_dir) for instance_dir in _instance_dirs(trial_root)]


def get_stats_until(trial_root: Path, *, cutoff_elapsed_s: int | None = None) -> list[Dict[str, Any]]:
    if cutoff_elapsed_s is None:
        return get_stats(trial_root)
    return [_stats_until(instance_dir, cutoff_elapsed_s) for instance_dir in _instance_dirs(trial_root)]


def get_custom_metrics(
    trial_root: Path,
    *,
    snapshot_dir: Path,
    cutoff_elapsed_s: int | None = None,
) -> dict[str, Any] | None:
    '''Return AFL++ custom metrics collected for one snapshot.'''

    return afl_fuzzer.get_custom_metrics(
        trial_root,
        snapshot_dir=snapshot_dir,
        cutoff_elapsed_s=cutoff_elapsed_s,
    )


def _instance_names(workers: Any) -> list[str]:
    '''Name the output directories of the AFL++ instances that fuzz together in a trial.'''
    if not isinstance(workers, int) or isinstance(workers, bool) or workers < 1:
        raise ValueError(f'runtime.workers of AFL++ must be a positive integer: {workers!r}')
    if workers == 1:
        # The name that AFL++ gives a single instance itself.
        return ['default']
    return ['main', *(f'secondary{index}' for index in range(1, workers))]


def _instance_dirs(trial_root: Path) -> list[Path]:
    work = Path(trial_root) / 'work'
    return sorted({path.parent for name in ('fuzzer_stats', 'plot_data') for path in work.glob(f'*/{name}')})


def _final_stats(instance_dir: Path) -> Dict[str, Any]:
    p = instance_dir / 'fuzzer_stats'
    if not p.exists():
        print(f"[aflplusplus] {p} doesn't exist.")
        return {}
    stats: Dict[str, str] = {}
    try:
        with p.open('r', encoding='utf-8', errors='replace') as f:
            for line in f:
                if ':' in line:
                    k, v = line.split(':', 1)
                    k, v = k.strip(), v.strip()
                    if k in ['execs_done', 'execs_per_sec']:
                        stats[k] = float(v)
        return stats
    except Exception:
        pass
    return {}


def _stats_until(instance_dir: Path, cutoff_elapsed_s: int) -> Dict[str, Any]:
    p = instance_dir / 'plot_data'
    if not p.exists():
        return _final_stats(instance_dir)

    latest: dict[str, float] | None = None
    first_after: dict[str, float] | None = None
    try:
        with p.open('r', encoding='utf-8', errors='replace') as f:
            for line in f:
                stripped_line = line.strip()
                if not stripped_line or stripped_line.startswith('#'):
                    continue
                parts = [part.strip() for part in stripped_line.split(',')]
                if len(parts) < 12:
                    continue
                relative_time = int(float(parts[0]))
                parsed = {
                    'execs_per_sec': float(parts[10]),
                    'execs_done': float(parts[11]),
                }
                if relative_time > int(cutoff_elapsed_s):
                    if first_after is None:
                        first_after = parsed
                    continue
                latest = parsed
    except Exception:
        latest = None
        first_after = None
    return latest or first_after or {}

