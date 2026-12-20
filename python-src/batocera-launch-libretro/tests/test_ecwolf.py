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

from batocera_launch.config.config import Config
from batocera_launch_libretro import Libretro
from batocera_launch_libretro.cores.ecwolf import Ecwolf

if TYPE_CHECKING:
    from pathlib import Path

    from pytest_mock import MockerFixture


def _core(mocker: MockerFixture, rom: Path) -> Ecwolf:
    config = mocker.Mock(spec=Config, rom=rom)
    return Ecwolf(mocker.Mock(spec=Libretro, config=config))


def _game(tmp_path: Path, files: list[str], ecwolf: str = '') -> Path:
    for name in files:
        (tmp_path / name).write_bytes(b'')
    rom = tmp_path / 'Game.ecwolf'
    rom.write_text(ecwolf)
    return rom


@pytest.mark.parametrize(
    ('files', 'ecwolf', 'expected'),
    [
        (['VSWAP.WL6', 'GAMEMAPS.WL6', 'mod.pk3'], '', 'VSWAP.WL6'),
        (['VSWAP.SOD', 'VSWAP.SD2', 'VSWAP.SD3'], '', 'VSWAP.SOD'),
        (['VSWAP.SOD', 'VSWAP.SD2', 'VSWAP.SD3'], '--data sd2\n', 'VSWAP.SD2'),
        (['gamemaps.n3d', 'vswap.n3d'], '', 'vswap.n3d'),
        (['VSWAP.WL6', 'mod.pk3'], '--file mod.pk3', 'mod.pk3'),
        (['audiohed.co7', 'maptemp.co7'], '', 'audiohed.co7'),
    ],
)
def test_ecwolf_resolves_dummy_file(
    tmp_path: Path, mocker: MockerFixture, files: list[str], ecwolf: str, expected: str
) -> None:
    rom = _game(tmp_path, files, ecwolf)
    assert _core(mocker, rom).rom_argument == tmp_path / expected


def test_ecwolf_relative_data_dir(tmp_path: Path, mocker: MockerFixture) -> None:
    (tmp_path / 'data').mkdir()
    (tmp_path / 'data' / 'VSWAP.WL6').write_bytes(b'')
    rom = _game(tmp_path, [], 'data --data wl6')
    assert _core(mocker, rom).rom_argument == tmp_path / 'data' / 'VSWAP.WL6'


def test_ecwolf_other_files_untouched(tmp_path: Path, mocker: MockerFixture) -> None:
    rom = tmp_path / 'mod.pk3'
    rom.write_bytes(b'')
    assert _core(mocker, rom).rom_argument == rom


def test_ecwolf_no_data_falls_back(tmp_path: Path, mocker: MockerFixture) -> None:
    rom = _game(tmp_path, ['readme.txt'])
    assert _core(mocker, rom).rom_argument == rom
