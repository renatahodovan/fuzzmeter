# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Admit memory-hungry measurement jobs only while the host has room for them.'''

from __future__ import annotations

import threading

from collections.abc import Iterator
from contextlib import contextmanager
from pathlib import Path

MEMINFO = Path('/proc/meminfo')
# Share of the host memory never promised to measurement jobs.
RESERVE_FRACTION = 0.1
# Allowance on top of the largest peak seen so far for a kind of job.
PEAK_HEADROOM = 1.5
# The available memory changes with the fuzzers too, so waiting jobs look again this often.
RECHECK_S = 5.0


class MemoryBudget:
    '''Admit jobs in arrival order while the host memory covers their measured peaks.

    Jobs are told apart by a key, such as the kind of the job and the image it runs. A job
    whose key has no measured peak yet runs alone. Once a peak is recorded, a job is
    admitted next to the running ones if the memory the host has available, less a reserve
    and less the peaks promised to the running jobs, covers its peak with some headroom.
    Promises are counted even after a running job has reached its peak and so already shows
    in the available memory, which errs on the safe side. Without /proc/meminfo, jobs run
    one at a time.
    '''

    def __init__(self, meminfo: Path = MEMINFO) -> None:
        self._meminfo = meminfo
        total = _meminfo_bytes(meminfo, 'MemTotal')
        self._reserve = int(total * RESERVE_FRACTION) if total is not None else 0
        self._condition = threading.Condition()
        self._peaks: dict[tuple[str, str], int] = {}
        self._promised = 0
        self._running = 0
        self._exclusive = False
        self._next_ticket = 0
        self._serving = 0

    @contextmanager
    def admit(self, key: tuple[str, str]) -> Iterator[None]:
        '''Wait until a job with the given key fits, and keep its peak promised while it runs.'''
        with self._condition:
            ticket = self._next_ticket
            self._next_ticket += 1
            while ticket != self._serving or not self._fits(key):
                self._condition.wait(RECHECK_S)
            need = self._need(key)
            exclusive = need is None
            if exclusive:
                self._exclusive = True
            self._promised += need or 0
            self._running += 1
            self._serving += 1
            self._condition.notify_all()
        try:
            yield
        finally:
            with self._condition:
                self._promised -= need or 0
                self._running -= 1
                if exclusive:
                    self._exclusive = False
                self._condition.notify_all()

    def record(self, key: tuple[str, str], peak_bytes: int | None) -> None:
        '''Remember the peak memory a finished job with the given key used.'''
        if peak_bytes is None:
            return
        with self._condition:
            self._peaks[key] = max(peak_bytes, self._peaks.get(key, 0))
            self._condition.notify_all()

    def _need(self, key: tuple[str, str]) -> int | None:
        peak = self._peaks.get(key)
        return None if peak is None else int(peak * PEAK_HEADROOM)

    def _fits(self, key: tuple[str, str]) -> bool:
        if self._running == 0:
            return True
        if self._exclusive:
            return False
        need = self._need(key)
        available = _meminfo_bytes(self._meminfo, 'MemAvailable')
        if need is None or available is None:
            return False
        return need <= available - self._reserve - self._promised


def _meminfo_bytes(meminfo: Path, field: str) -> int | None:
    try:
        lines = meminfo.read_text(encoding='utf-8').splitlines()
    except OSError:
        return None
    for line in lines:
        name, _, value = line.partition(':')
        if name == field:
            return int(value.split()[0]) * 1024
    return None


MEMORY_BUDGET = MemoryBudget()
