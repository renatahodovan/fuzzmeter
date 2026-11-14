from __future__ import annotations

import logging
import math
import os
import re
import signal
import subprocess
import time

from pathlib import Path
from typing import Any, Dict

from fuzzmeter.resources.instrumentation import utils

LOG = logging.getLogger(__name__)


def fuzz(input_corpus, output_corpus, target_binary, input_mode: str):
    """Run fuzzer. Wrapper that uses the defaults when calling
    run_fuzzer."""
    run_fuzzer(input_corpus, output_corpus, target_binary)


def run_fuzzer(input_corpus, output_corpus, target_binary, extra_flags=None):
    """Run fuzzer."""
    if extra_flags is None:
        extra_flags = []

    # Seperate out corpus and crash directories as sub-directories of
    # |output_corpus| to avoid conflicts when corpus directory is reloaded.
    crashes_dir = os.path.join(output_corpus, 'crashes')
    output_corpus = os.path.join(output_corpus, 'corpus')
    os.makedirs(crashes_dir, exist_ok=True)
    os.makedirs(output_corpus, exist_ok=True)

    utils.apply_configured_env(utils.get_runtime_env())
    extra_flags = list(utils.get_runtime_args()) + list(extra_flags)
    # The flags of libFuzzer that a campaign sets in FM_LIBFUZZER_FLAGS go after the flags of the
    # fuzzer, which they override (the last one wins), but in front of an -ignore_remaining_args=1,
    # after which libFuzzer reads no flag of its own.
    ignore = '-ignore_remaining_args=1'
    end = extra_flags.index(ignore) if ignore in extra_flags else len(extra_flags)
    extra_flags[end:end] = os.environ.get('FM_LIBFUZZER_FLAGS', '').split()
    if not _has_timeout_flag(extra_flags):
        target_timeout_s = utils.get_fuzz_target_timeout_s(default=1.0)
        if target_timeout_s is not None:
            # In front of the runtime args: libFuzzer stops reading flags at an
            # -ignore_remaining_args=1 among them, which custom mutators use to
            # take options of their own.
            extra_flags.insert(0, f'-timeout={max(1, math.ceil(target_timeout_s))}')

    # Enable symbolization if needed.
    # Note: if the flags are like `symbolize=0:..:symbolize=1` then
    # only symbolize=1 is respected.
    for flag in extra_flags:
        if flag.startswith('-focus_function'):
            if 'ASAN_OPTIONS' in os.environ:
                os.environ['ASAN_OPTIONS'] += ':symbolize=1'
            else:
                os.environ['ASAN_OPTIONS'] = 'symbolize=1'
            if 'UBSAN_OPTIONS' in os.environ:
                os.environ['UBSAN_OPTIONS'] += ':symbolize=1'
            else:
                os.environ['UBSAN_OPTIONS'] = 'symbolize=1'
            break

    flags = [f'-artifact_prefix={crashes_dir}/']
    dictionary_path = utils.get_dictionary_path()
    if dictionary_path:
        flags.append('-dict=' + dictionary_path)

    command = [target_binary, *flags, output_corpus, input_corpus, *extra_flags]
    print('Running libFuzzer command:', ' '.join(command))
    _run_command(command, idle_limit_s=_idle_limit_s(extra_flags))


# A child job of a libFuzzer fork-mode run that makes no CPU progress for this long
# is considered hung. libFuzzer's own -timeout is delivered by SIGALRM and its handler
# can deadlock (e.g. when the alarm interrupts the target inside malloc), after which
# the fork parent waits for the child forever.
IDLE_LIMIT_MIN_S = 30.0
IDLE_LIMIT_TIMEOUT_FACTOR = 10
WATCHDOG_POLL_S = 0.5


def _idle_limit_s(flags: list[str]) -> float:
    timeout_s = 1.0
    for flag in flags:
        match = re.fullmatch(r'-timeout=(\d+)', flag)
        if match:
            timeout_s = float(match.group(1))
    return max(IDLE_LIMIT_MIN_S, IDLE_LIMIT_TIMEOUT_FACTOR * timeout_s)


def _read_proc_cpu(pid: int) -> tuple[str, int, str] | None:
    """Return (state, utime+stime ticks, comm) of a process, None if it is gone."""
    try:
        with open(f'/proc/{pid}/stat', encoding='utf-8', errors='replace') as f:
            stat = f.read()
    except OSError:
        return None
    comm = stat[stat.index('(') + 1:stat.rindex(')')]
    fields = stat[stat.rindex(')') + 2:].split()
    try:
        return fields[0], int(fields[11]) + int(fields[12]), comm
    except (IndexError, ValueError):
        return None


def _kill_idle_children(parent_pid: int, comm: str, idle_limit_s: float,
                        seen: dict[int, tuple[int, float]]) -> int:
    """Kill children of the fuzzer (same process group, same executable name)
    that are sleeping without any CPU progress for idle_limit_s. Returns the
    number of processes killed."""
    killed = 0
    now = time.monotonic()
    alive = set()
    try:
        entries = os.listdir('/proc')
    except OSError:
        return 0
    for entry in entries:
        if not entry.isdigit() or int(entry) == parent_pid:
            continue
        pid = int(entry)
        info = _read_proc_cpu(pid)
        if info is None or info[2] != comm:
            continue
        try:
            if os.getpgid(pid) != parent_pid:
                continue
        except OSError:
            continue
        state, ticks, _ = info
        alive.add(pid)
        previous = seen.get(pid)
        if previous is None or previous[0] != ticks:
            seen[pid] = (ticks, now)
        elif state in ('S', 'D') and now - previous[1] > idle_limit_s:
            LOG.warning('libFuzzer child %d made no progress for %.0fs, killing it', pid, now - previous[1])
            try:
                os.kill(pid, signal.SIGKILL)
                killed += 1
            except OSError:
                pass
            seen.pop(pid, None)
    for pid in list(seen):
        if pid not in alive:
            del seen[pid]
    return killed


def _run_command(command: list[str], idle_limit_s: float) -> None:
    """Run libFuzzer and kill hung fork-mode children while it runs. The kills
    show up as crashes for libFuzzer, which then goes on with the other jobs."""
    proc = subprocess.Popen(command, stdout=subprocess.DEVNULL, start_new_session=True)
    comm = os.path.basename(command[0])[:15]
    seen: dict[int, tuple[int, float]] = {}
    kills = 0
    try:
        while True:
            try:
                proc.wait(timeout=WATCHDOG_POLL_S)
                break
            except subprocess.TimeoutExpired:
                kills += _kill_idle_children(proc.pid, comm, idle_limit_s, seen)
    except BaseException:
        proc.kill()
        proc.wait()
        raise
    utils.report_exit(command, proc.returncode)
    if proc.returncode != 0 and not kills:
        raise subprocess.CalledProcessError(proc.returncode, command)
    if kills:
        LOG.warning('libFuzzer exited with %d after %d hung children were killed', proc.returncode, kills)


def _has_timeout_flag(flags: list[str]) -> bool:
    return any(flag == '-timeout' or flag.startswith('-timeout=') for flag in flags)


def get_output_paths(live_out: Path, runtime_config: dict[str, Any]) -> Dict[str, Any]:
    """Tell the runner where to find corpus/crashes/hangs inside live_out."""
    p = Path(live_out)
    return {
        # The runner hands us the parent output directory. LibFuzzer stores
        # the live corpus in the dedicated corpus/ subdirectory.
        'corpus_root': p / 'corpus',
        'crashes_root': p / 'crashes',
        'hangs_root': p / 'hangs',
        # The artifacts of timeouts, OOMs and slow units go to the crashes as well.
        'non_crash_prefixes': ('timeout-', 'oom-', 'slow-unit-'),
    }

# #73348: cov: 44138 ft: 40833 corp: 1553 exec/s: 2237 oom/timeout/crash: 0/0/1 time: 52s job: 8 dft_time: 0
_LIBFUZZER_DONE = re.compile(
    r'^#(?P<execs_done>\d+):.*?exec/s:\s+(?P<execs_per_sec>[0-9.]+).*?time:\s+(?P<time_s>\d+)s',
    re.IGNORECASE | re.MULTILINE,
)

def get_stats(trial_root: Path) -> Dict[str, Any]:
    """Best-effort stats extraction (optional)."""
    return get_stats_until(trial_root)


def get_stats_until(trial_root: Path, *, cutoff_elapsed_s: int | None = None) -> Dict[str, Any]:
    """Best-effort stats extraction up to a logical trial elapsed time."""
    stats_path = Path(trial_root) / 'logs' / 'fuzzer.log'
    if not stats_path.exists():
        return {}
    try:
        text = stats_path.read_text(encoding='utf-8', errors='ignore')
        latest = None
        for match in _LIBFUZZER_DONE.finditer(text):
            elapsed_s = int(match.group('time_s'))
            if cutoff_elapsed_s is not None and elapsed_s > int(cutoff_elapsed_s):
                continue
            latest = match
        if latest is None:
            return {}
        return {
            'execs_per_sec': float(latest.group('execs_per_sec')),
            'execs_done': float(latest.group('execs_done')),
        }
    except Exception as e:
        LOG.warning('Failed to extract libFuzzer stats: %s', e)
        return {}
