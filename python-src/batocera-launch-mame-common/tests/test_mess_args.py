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

from pathlib import Path
from typing import TYPE_CHECKING, cast

import pytest

from batocera_launch.rom import Rom
from batocera_launch_mame_common.mess_args import (
    get_blank_disk_args,
    get_mess_control_type,
    get_mess_media_args,
    get_mess_system_args,
)
from batocera_launch_mame_common.mess_system_info import MessSystemInfo

if TYPE_CHECKING:
    from batocera_launch import SystemConfig


class _Config(dict[str, str]):
    def get_str(self, key: str, default: str | None = None, /) -> str | None:
        return self.get(key, default)

    def get_int(self, key: str, default: int | None = None, /) -> int | None:
        return int(self[key]) if key in self else default

    def get_bool(self, key: str, default: bool = False, /) -> bool:
        return self[key] == '1' if key in self else default


def _config(**options: str) -> SystemConfig:
    return cast('SystemConfig', _Config(options))


@pytest.mark.parametrize(
    ('system', 'rom', 'options', 'expected'),
    [
        ('adam', 'game.DDP', {}, '-cass1'),
        ('dragon64', 'game.dsk', {}, '-flop1'),
        ('sc3000', 'game.sg', {}, '-cart'),
        ('segaai', 'game.wav', {}, '-cass'),
        ('mc10', 'game.zip', {}, '-cass'),
        ('mc10', 'game.rom', {}, '-cart'),
        ('mc10', 'game.rom', {'altromtype': 'cass'}, '-cass'),
        ('other', 'game.zip', {}, '-quik'),
    ],
)
def test_media_type(system: str, rom: str, options: dict[str, str], expected: str) -> None:
    path = Rom(Path(rom), None)
    info = MessSystemInfo(system, 'quik', None)
    assert get_mess_media_args(_config(**options), system, path, info, system) == [expected, path]


@pytest.mark.parametrize(('size', 'expected'), [(143360, '-flop1'), (819200, '-flop3')])
def test_apple2gs_disk_size(tmp_path: Path, size: int, expected: str) -> None:
    (tmp_path / 'game.po').write_bytes(bytes(size))
    rom = Rom(tmp_path / 'game.po', None)
    info = MessSystemInfo('apple2gs', 'flop3', None)
    assert get_mess_media_args(_config(), 'apple2gs', rom, info, 'apple2gs')[0] == expected


def test_macintosh_boot_disk_takes_the_first_drive() -> None:
    rom = Rom(Path('game.img'), None)
    info = MessSystemInfo('maclc3', 'flop1', None)
    args = get_mess_media_args(_config(bootdisk='macos75'), 'macintosh', rom, info, 'maclc3')
    assert args == ['-flop1', Path('/userdata/bios/macos75.img'), '-flop2', rom]


def test_system_args() -> None:
    rom = Rom(Path('game.dsk'), None)
    assert get_mess_system_args(_config(ramsize='128'), 'macintosh', rom, 'maclc3', '', ti99_32kram=False) == [
        '-ramsize',
        '80M',
    ]
    assert '32kmem' not in get_mess_system_args(_config(), 'ti99', rom, 'ti99_4a', '', ti99_32kram=False)
    assert '32kmem' in get_mess_system_args(_config(), 'ti99', rom, 'ti99_4a', '', ti99_32kram=True)


def test_joyport_needs_an_apple2_plus() -> None:
    config = _config(gameio='joyport')
    assert get_mess_control_type(config, 'apple2', 'apple2p') == 'joyport'
    assert get_mess_control_type(config, 'apple2', 'apple2ee') == 'none'


def test_blank_disk_goes_to_the_free_drive(tmp_path: Path) -> None:
    disk = tmp_path / 'disk'
    disk.touch()
    assert get_blank_disk_args(_config(), 'fmtowns', 'fmtowns', disk) == []
    assert get_blank_disk_args(_config(addblankdisk='1'), 'fmtowns', 'fmtmarty', disk) == ['-flop', disk]
    config = _config(addblankdisk='1', altromtype='flop2')
    assert get_blank_disk_args(config, 'fmtowns', 'fmtowns', disk) == ['-flop1', disk]
