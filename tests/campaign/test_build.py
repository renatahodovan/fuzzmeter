# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Build the images of every fuzzer x fuzz target pair of the campaign config, one pair per test.'''

from __future__ import annotations

import os
import uuid

from dataclasses import replace
from pathlib import Path

from fuzzmeter.artifacts.builder import _build_images
from fuzzmeter.artifacts.extract import extract_fuzz_binaries
from fuzzmeter.config import CampaignCase, CampaignConfig
from fuzzmeter.docker import DockerRuntime


def test_build(campaign_config: CampaignConfig, case: CampaignCase, tmp_path: Path) -> None:
    pair_config = replace(campaign_config, cases=[case])
    _build_images(campaign_config=pair_config, run_dir=tmp_path)
    # A run takes the fuzz targets out of the images, so an image that does not install one is broken too.
    extract_fuzz_binaries(
        campaign_config=pair_config,
        run_dir=tmp_path,
        docker_runtime=DockerRuntime(
            fuzzer_dirs=pair_config.fuzzer_dirs,
            out_src=str(tmp_path),
            run_user=f'{os.getuid()}:{os.getgid()}',
            run_id=str(uuid.uuid4()),
            memory=pair_config.settings.memory,
            memory_swap=pair_config.settings.memory_swap,
        ),
    )
