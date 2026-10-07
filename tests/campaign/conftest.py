# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Parametrize the campaign tests by the fuzzer x fuzz target pairs of a campaign config.

The tests build Docker images and fuzz, so they take hours: they only run when the FM_CAMPAIGN_CONFIG
environment variable names the config, and pytest is started from the checkout root, as `fuzzmeter run`
is. The config is not a command line option because pytest only knows the options of this conftest when
the command line names a path in this directory. The directory has no __init__.py, so the unittest
discovery of the unit tests does not find them.
'''

from __future__ import annotations

import functools
import os

from pathlib import Path

import pytest

from fuzzmeter.cli import _docker_command_available, _resolve_resource_dirs
from fuzzmeter.config import CampaignConfig, load_campaign_config


@functools.cache
def _load(path: Path) -> CampaignConfig:
    return load_campaign_config(
        fuzzer_dirs=_resolve_resource_dirs(None, checkout_subdir='fuzzers', label='Fuzzer'),
        benchmark_dirs=_resolve_resource_dirs(None, checkout_subdir='benchmarks', label='Benchmark'),
        text=path.read_text(encoding='utf-8'),
    )


def pytest_generate_tests(metafunc: pytest.Metafunc) -> None:
    if 'case' not in metafunc.fixturenames:
        return
    path = os.environ.get('FM_CAMPAIGN_CONFIG')
    if not path:
        metafunc.parametrize('case', [pytest.param(None, marks=pytest.mark.skip(reason='needs FM_CAMPAIGN_CONFIG'))])
        return
    metafunc.parametrize('case', _load(Path(path).resolve()).cases, ids=lambda case: f'{case.fuzzer.id}@{case.fuzz_target.spec}')


@pytest.fixture(scope='session')
def campaign_config_path() -> Path:
    if not _docker_command_available('version') or not _docker_command_available('buildx', 'version'):
        pytest.skip('Docker or Docker Buildx is not available')
    return Path(os.environ['FM_CAMPAIGN_CONFIG']).resolve()


@pytest.fixture(scope='session')
def campaign_config(campaign_config_path: Path) -> CampaignConfig:
    return _load(campaign_config_path)
