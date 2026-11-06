# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Validate RAM workspaces and preserve their contents as verified archives.'''

from __future__ import annotations

import ctypes
import logging
import os
import re
import shutil
import signal
import subprocess
import sys
import tarfile
import tempfile

from contextlib import contextmanager
from pathlib import Path
from typing import Iterator

LOG = logging.getLogger(__name__)


def _filesystem_type(path: Path) -> int:
    # f_type is the first native long on Linux. Reserve enough aligned space
    # for the remaining architecture-dependent struct statfs fields.
    fields = (ctypes.c_long * 64)()
    libc = ctypes.CDLL(None, use_errno=True)
    if libc.statfs(os.fsencode(path), ctypes.byref(fields)):
        errno = ctypes.get_errno()
        raise OSError(errno, os.strerror(errno), str(path))
    return fields[0] & 0xFFFFFFFF


def preflight(root: Path, run_dir: Path, run_id: str, trial_workers: int, memory: str | None) -> Path:
    '''Validate the backing filesystem and reserve an exclusive run directory.'''
    if not root.is_absolute():
        raise ValueError('run.tmpfs_workdir must be an absolute path')
    root = root.resolve()
    if root == run_dir.resolve() or run_dir.resolve() in root.parents:
        raise ValueError(f'run.tmpfs_workdir must not be inside the run directory: {root}')
    root.mkdir(parents=True, exist_ok=True)
    if sys.platform != 'linux':
        raise ValueError('run.tmpfs_workdir requires Linux; Docker Desktop cannot bind the host RAM filesystem')
    fs_type = _filesystem_type(root)
    if fs_type not in (0x01021994, 0x858458F6):
        name = subprocess.check_output(['stat', '-f', '-c', '%T', '--', str(root)], text=True).strip()
        raise ValueError(f'run.tmpfs_workdir {root} uses {name} (0x{fs_type:x}), expected tmpfs or ramfs')
    for command in ('tar', 'zstd'):
        if shutil.which(command) is None:
            raise ValueError(f'run.tmpfs_workdir requires {command} on PATH')
    if memory is not None:
        match = re.fullmatch(r'(\d+(?:\.\d+)?)\s*([bkmg]?)', str(memory).lower())
        if match:
            required = int(float(match[1]) * 1024 ** {'': 0, 'b': 0, 'k': 1, 'm': 2, 'g': 3}[match[2]]) * trial_workers
            free = shutil.disk_usage(root).free
            if free < required:
                LOG.warning('tmpfs %s has %d free bytes, below %d concurrent trials x run.memory (%d bytes)',
                            root, free, trial_workers, required)
    destination = root / run_id
    try:
        destination.mkdir()
    except FileExistsError as exc:
        raise ValueError(f'tmpfs run directory already exists: {destination}; preserve and recover it manually') from exc
    return destination


def _run_command(command: list[str]) -> None:
    with subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, start_new_session=True) as proc:
        try:
            _, stderr = proc.communicate()
        except BaseException:
            if proc.poll() is None:
                os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()
            raise
        if proc.returncode:
            raise RuntimeError(f'{command[0]} exited with {proc.returncode}: {stderr.decode(errors="replace")}')


def archive_fuzz_dir(fuzz_dir: Path, measurement_cpus: str | None = None) -> bool:
    '''Archive a stopped trial, retaining all RAM data if publication fails.'''
    live = fuzz_dir.resolve()
    temporary: Path | None = None
    try:
        if not fuzz_dir.is_symlink():
            raise ValueError(f'Expected a tmpfs symlink: {fuzz_dir}')
        cpus = measurement_cpus or os.environ.get('FM_MEASUREMENT_CPUS')
        prefix = ['nice', '-n', '19']
        if sys.platform == 'linux':
            prefix += ['ionice', '-c', '3']
            if cpus:
                prefix += ['taskset', '-c', cpus]
        fd, name = tempfile.mkstemp(prefix='.fuzz.', suffix='.tar.zst', dir=fuzz_dir.parent)
        os.close(fd)
        temporary = Path(name)
        _run_command([*prefix, 'tar', '-I', 'zstd -T1 -3', '-cf', str(temporary), '-C', str(live.parent), live.name])
        _run_command([*prefix, 'zstd', '-t', '--', str(temporary)])
        os.replace(temporary, fuzz_dir.parent / 'fuzz.tar.zst')
        temporary = None
        fuzz_dir.unlink()
        shutil.rmtree(live)
        if not any(live.parent.iterdir()):
            live.parent.rmdir()
        return True
    except BaseException as exc:
        LOG.error('TMPFS DATA RETAINED at %s; could not archive %s: %s', live, fuzz_dir, exc)
        return False
    finally:
        if temporary is not None:
            try:
                temporary.unlink(missing_ok=True)
            except OSError:
                LOG.warning('Could not remove incomplete archive %s', temporary)


@contextmanager
def archived_fuzz_dir(source: Path, tmp_root: Path) -> Iterator[Path]:
    '''Yield a live directory or safely extract its adjacent archive temporarily.'''
    if source.is_dir():
        yield source
        return
    archive = source.parent / 'fuzz.tar.zst'
    if not archive.is_file():
        raise FileNotFoundError(f'Neither fuzz directory {source} nor archive {archive} exists')
    tmp_root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='replay-', dir=tmp_root) as name:
        destination = Path(name)
        with subprocess.Popen(['zstd', '-dc', '--', str(archive)], stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL, start_new_session=True) as proc:
            try:
                assert proc.stdout is not None
                with tarfile.open(fileobj=proc.stdout, mode='r|') as contents:
                    contents.extractall(destination, filter='data')
                proc.stdout.close()
                if proc.wait():
                    raise RuntimeError(f'Could not decompress archive {archive}')
            finally:
                if proc.poll() is None:
                    proc.kill()
                    proc.wait()
        fuzz = destination / 'fuzz'
        if not fuzz.is_dir():
            raise ValueError(f'Archive {archive} contains no fuzz directory')
        yield fuzz
