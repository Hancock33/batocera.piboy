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
from batocera_launch_libretro.cores import mupen64plus_next
from batocera_launch_libretro.cores.mupen64plus_next import Mupen64PlusNext

if TYPE_CHECKING:
    from pathlib import Path

    from pytest_mock import MockerFixture


@pytest.mark.parametrize(
    ('settings', 'backend', 'forced'),
    [
        ({}, 'glcore', None),
        ({'mupen64plus-rdpPlugin': 'gliden64'}, 'glcore', None),
        ({'mupen64plus-rdpPlugin': 'parallel'}, 'glcore', 'vulkan'),
        ({'mupen64plus-rdpPlugin': 'parallel'}, 'gl', 'vulkan'),
    ],
)
def test_mupen64plus_next_parallel_forces_vulkan(
    mocker: MockerFixture, settings: dict[str, str], backend: str, forced: str | None
) -> None:
    core = Mupen64PlusNext(mocker.Mock(spec=Libretro, config=Config(settings)))

    assert core.force_gfx_backend(backend) == forced


@pytest.fixture
def userdata(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    for directory in ('bios', 'roms/n64', 'roms/n64dd'):
        (tmp_path / directory).mkdir(parents=True)

    monkeypatch.setattr(mupen64plus_next, 'BIOS', tmp_path / 'bios')
    monkeypatch.setattr(mupen64plus_next, 'ROMS', tmp_path / 'roms')
    monkeypatch.setattr(mupen64plus_next, '_BLANK_CARTRIDGE', tmp_path / 'run' / 'blank.z64')

    return tmp_path


def _core(mocker: MockerFixture, rom: Path, system: str = 'n64dd') -> Mupen64PlusNext:
    rom.write_bytes(b'')
    return Mupen64PlusNext(mocker.Mock(spec=Libretro, config=Config({}), rom=rom, system=system))


@pytest.mark.parametrize(
    ('disk', 'files', 'expected'),
    [
        ('Game.ndd', ['n64dd/Game.z64'], 'n64dd/Game.z64'),
        ('Game.ndd', ['n64/Game.v64'], 'n64/Game.v64'),
        ('Game.ndd', ['n64/Game.z64', 'n64dd/Game.n64'], 'n64dd/Game.n64'),
        ('Game.ndd', ['n64dd/Game.n64', 'n64dd/Game.z64'], 'n64dd/Game.z64'),
        ('Game.NDD', ['n64/GAME.Z64'], 'n64/GAME.Z64'),
        # the name which the core looks for by itself
        ('Game.z64.ndd', ['n64dd/Game.z64'], 'n64dd/Game.z64'),
        # dots in the name are not a suffix
        ('Game v1.2.ndd', ['n64/Game v1.2.z64', 'n64/Game v1.z64'], 'n64/Game v1.2.z64'),
    ],
)
def test_mupen64plus_next_disk_with_cartridge(
    mocker: MockerFixture, userdata: Path, disk: str, files: list[str], expected: str
) -> None:
    for file in files:
        (userdata / 'roms' / file).write_bytes(b'')

    rom = userdata / 'roms' / 'n64dd' / disk
    core = _core(mocker, rom)

    assert core.get_command_arguments() == [rom, '--subsystem', 'ndd', userdata / 'roms' / expected]
    assert core.rom_argument is None
    assert not (userdata / 'run').exists()


def test_mupen64plus_next_disk_without_cartridge(mocker: MockerFixture, userdata: Path) -> None:
    (userdata / 'roms' / 'n64' / 'Other.z64').write_bytes(b'')
    rom = userdata / 'roms' / 'n64dd' / 'Game.ndd'
    blank = userdata / 'run' / 'blank.z64'

    assert _core(mocker, rom).get_command_arguments() == [rom, '--subsystem', 'ndd', blank]

    data = blank.read_bytes()
    # what the core checks: the signature, at least 4096 bytes, and a media type other than C
    assert data[:4] == b'\x80\x37\x12\x40'
    assert len(data) == 1024 * 1024
    assert data[0x3B:0x3C] == b'N'


@pytest.mark.parametrize('system', ['n64', 'n64dd'])
def test_mupen64plus_next_cartridge(mocker: MockerFixture, userdata: Path, system: str) -> None:
    rom = userdata / 'roms' / system / 'Game.z64'
    core = _core(mocker, rom, system)

    assert core.get_command_arguments() is None
    assert core.rom_argument == rom


@pytest.mark.parametrize(
    ('rom', 'copied'),
    [('n64dd/Game.ndd', True), ('n64dd/Game.z64', True), ('n64/Game.z64', False)],
)
def test_mupen64plus_next_installs_ipl(mocker: MockerFixture, userdata: Path, rom: str, copied: bool) -> None:
    (userdata / 'bios' / '64DD_IPL.bin').write_bytes(b'ipl')

    _core(mocker, userdata / 'roms' / rom, rom.split('/')[0]).get_command_arguments()

    ipl = userdata / 'bios' / 'Mupen64plus' / 'IPL.n64'
    assert ipl.exists() == copied
    if copied:
        assert ipl.read_bytes() == b'ipl'


def test_mupen64plus_next_keeps_ipl(mocker: MockerFixture, userdata: Path) -> None:
    ipl = userdata / 'bios' / 'Mupen64plus' / 'IPL.n64'
    ipl.parent.mkdir()
    ipl.write_bytes(b'mine')
    (userdata / 'bios' / '64DD_IPL.bin').write_bytes(b'other')

    _core(mocker, userdata / 'roms' / 'n64dd' / 'Game.ndd').get_command_arguments()

    assert ipl.read_bytes() == b'mine'


def test_mupen64plus_next_without_ipl(mocker: MockerFixture, userdata: Path) -> None:
    _core(mocker, userdata / 'roms' / 'n64dd' / 'Game.ndd').get_command_arguments()

    assert not (userdata / 'bios' / 'Mupen64plus').exists()
