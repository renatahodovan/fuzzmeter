# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Read the CPU topology of the host for pinning containers to cores.'''

from __future__ import annotations

import os

from pathlib import Path

SYS_CPU = Path('/sys/devices/system/cpu')


def physical_cores(sys_cpu: Path = SYS_CPU) -> list[list[int]]:
    '''Return the logical CPUs that this process may use, grouped by physical core.

    The siblings of a core (its hyperthreads) are listed in ascending order, and the cores in
    the order of their first sibling. Only Linux tells the topology this way.
    '''
    if not hasattr(os, 'sched_getaffinity') or not sys_cpu.is_dir():
        raise RuntimeError('Pinning containers to CPU cores needs a Linux host')
    cores: dict[tuple[str, str], list[int]] = {}
    for cpu in sorted(os.sched_getaffinity(0)):
        topology = sys_cpu / f'cpu{cpu}' / 'topology'
        package = (topology / 'physical_package_id').read_text(encoding='utf-8').strip()
        core = (topology / 'core_id').read_text(encoding='utf-8').strip()
        cores.setdefault((package, core), []).append(cpu)
    return list(cores.values())
