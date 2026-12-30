# This file is part of The Batocera Linux Distribution (https://batocera.org).
# Copyright (c) 2026 The Batocera Team.
#
# The Batocera Linux Distribution is free software: you can redistribute it
# and/or modify it under the terms of the GNU Lesser General Public License
# as published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# The Batocera Linux Distribution is distributed in the hope that it will be
# useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser
# General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with The Batocera Linux Distribution. If not, see
# <https://www.gnu.org/licenses/>.
#
# YOU MUST RETAIN THE LICENSE AND COPYRIGHT NOTICES ABOVE IN ANY
# REDISTRIBUTED VERSION OF THIS FILE.

from __future__ import annotations

from typing import TYPE_CHECKING

import pytest

from batocera_launch.emulators import vcmi
from batocera_launch.emulators.vcmi import Vcmi

if TYPE_CHECKING:
    from pathlib import Path

    from pytest_mock import MockerFixture

    from batocera_launch import SystemConfig

pytestmark = [
    pytest.mark.launch_config_emulator('vcmi'),
    pytest.mark.launch_config_system('vcmi'),
]


async def _configure(mocker: MockerFixture, launch_config: SystemConfig, data: Path) -> None:
    mocker.patch.object(vcmi, '_DATA', data)
    command = await Vcmi(config=launch_config, profiler=mocker.Mock()).configure()
    assert command.args == ['vcmiclient']


def _make_mod(data: Path, folder: str) -> Path:
    mod = data / 'Mods' / 'vcmi'
    (mod / folder).mkdir(parents=True)
    (mod / 'mod.json').write_text('{}')
    return mod


async def test_outdated_mod_is_moved(mocker: MockerFixture, launch_config: SystemConfig, tmp_path: Path) -> None:
    mod = _make_mod(tmp_path, 'Data')
    (tmp_path / 'old-vcmi-mod').mkdir()

    await _configure(mocker, launch_config, tmp_path)

    assert not mod.exists()
    assert (tmp_path / 'old-vcmi-mod-2' / 'Data').is_dir()


async def test_current_mod_is_kept(mocker: MockerFixture, launch_config: SystemConfig, tmp_path: Path) -> None:
    mod = _make_mod(tmp_path, 'Content')

    await _configure(mocker, launch_config, tmp_path)

    assert mod.is_dir()


async def test_no_mod(mocker: MockerFixture, launch_config: SystemConfig, tmp_path: Path) -> None:
    await _configure(mocker, launch_config, tmp_path)

    assert not list(tmp_path.iterdir())
