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

import zipfile
from pathlib import Path

import pytest

from batocera_launch.rom import Rom
from batocera_launch_mame_common import autorun
from batocera_launch_mame_common.atom import is_atom_floppy
from batocera_launch_mame_common.mess_system_info import MessSystemInfo

_GENERIC = MessSystemInfo('system', 'cart', r'RUN\n')


def _autorun(
    config_dir: Path, system: str, rom: str, /, alt_rom_type: str | None = None, soft_list: str = ''
) -> tuple[str, int]:
    return autorun.get_autorun_command(config_dir, system, Rom(Path(rom), None), _GENERIC, alt_rom_type, soft_list)


@pytest.mark.parametrize(
    ('system', 'rom', 'alt_rom_type', 'soft_list', 'expected'),
    [
        ('bbcmicro', 'game.ssd', None, '', (r'*cat\n\n\n\n*exec !boot\n', 3)),
        ('bbcmicro', 'game.zip', 'cass', '', (r'*tape\nchain""\n', 2)),
        ('bbcmicro', 'game.zip', None, 'bbcm_flop', (r'*cat\n\n\n\n*exec !boot\n', 3)),
        ('bbcmicro', 'game.zip', None, 'bbcb_flop_orig', (r'*cat\n\n\n\n*exec !boot\n', 3)),
        ('bbcmicro', 'game.zip', None, 'bbcm_cart', ('', 0)),
        ('fm7', 'game.zip', 'cass', '', (r'LOADM”“,,R\n', 5)),
        ('fm7', 'game.zip', 'flop1', '', ('', 0)),
        ('coco', 'game.ccc', None, '', ('', 2)),
        ('coco', 'game.cas', None, '', (r'CLOADM:EXEC\n', 2)),
        ('coco', 'game.bas.cas', None, '', (r'CLOAD:RUN\n', 2)),
        ('dragon64', 'GAME.DSK', None, '', (r'LOADM "GAME":EXEC\n', 2)),
        ('mc10', 'game.zip', None, 'mc10', (r'CLOAD\n', 2)),
        ('mc10', 'game.wav', None, '', (r'CLOAD\n', 2)),
        ('mc10', 'game.rom', None, '', ('', 2)),
        ('other', 'game.zip', None, '', (r'RUN\n', 0)),
    ],
)
def test_autorun(
    tmp_path: Path, system: str, rom: str, alt_rom_type: str | None, soft_list: str, expected: tuple[str, int]
) -> None:
    assert _autorun(tmp_path, system, rom, alt_rom_type, soft_list) == expected


def test_atom_floppy_uses_the_shipped_override(tmp_path: Path) -> None:
    command, delay = _autorun(tmp_path, 'atom', 'JetSetMn.dsk')
    assert command == r'\n*DOS\n*DIR\n*RUN"LOADER"\n'
    assert delay == 1
    # not a floppy
    assert _autorun(tmp_path, 'atom', 'jetsetmn.tap') == (r'RUN\n', 1)


def test_user_override(tmp_path: Path) -> None:
    autoload = tmp_path / 'autoload'
    autoload.mkdir()
    (autoload / 'coco_cass_autoload.csv').write_text("# comment\nGame;'CLOAD:EXEC'\n")
    assert _autorun(tmp_path, 'coco', 'game.cas') == (r'CLOAD:EXEC\n', 2)

    # the toml file wins over the older csv one
    (autoload / 'coco_cass_autoload.toml').write_text("GAME = 'CLOADM'\n")
    assert _autorun(tmp_path, 'coco', 'game.cas') == (r'CLOADM\n', 2)


def test_software_list_usage(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(autorun, '_SOFT_LIST_HASH_DIR', tmp_path)
    (tmp_path / 'coco_cart.xml').write_text(
        '<softwarelist><software name="game"><info name="usage" value="EXEC 49152"/></software></softwarelist>'
    )
    assert _autorun(tmp_path, 'coco', 'game.zip', None, 'coco_cart') == (r'EXEC 49152\n', 2)
    assert _autorun(tmp_path, 'coco', 'unknown.zip', None, 'coco_cart') == ('', 2)


def test_atom_floppy_in_zip(tmp_path: Path) -> None:
    for name, content in (('floppy.zip', 'disc.40T'), ('tape.zip', 'game.tap')):
        with zipfile.ZipFile(tmp_path / name, 'w') as archive:
            archive.writestr(content, '')
    (tmp_path / 'broken.zip').write_bytes(b'not a zip')

    assert is_atom_floppy(tmp_path / 'floppy.zip')
    assert not is_atom_floppy(tmp_path / 'tape.zip')
    assert not is_atom_floppy(tmp_path / 'broken.zip')


def test_mess_system_info() -> None:
    assert MessSystemInfo.load('apple2') == MessSystemInfo('apple2ee', 'flop1', None)
    adam = MessSystemInfo.load('adam')
    assert adam is not None
    assert adam.name == 'adam'
    assert MessSystemInfo.load('not a system') is None
