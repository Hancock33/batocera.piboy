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

import shutil
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import BatoceraException, Command, Emulator, HotkeysContext

_ROM_DIR: Final = Path('/userdata/roms/ports/quake2')
_SOURCE_DIR: Final = Path('/usr/bin/vkquake2')

_NAME_FALLBACKS: Final = (
    ('reckoning', 'xatrix'),
    ('zaero', 'zaero'),
    ('zero', 'rogue'),
    ('destruction', 'smd'),
)


def _game_directory(rom: Path) -> str:
    # .quake2 files hold the game folder, e.g. xatrix. Empty files fall back to the file name.
    lines = rom.read_text(encoding='utf-8').splitlines() if rom.is_file() else []
    directory = lines[0].strip().strip('/').lower() if lines else ''

    if directory and '/' not in directory and directory not in {'.', '..'}:
        return directory

    name = rom.name.lower()
    return next((folder for word, folder in _NAME_FALLBACKS if word in name), 'baseq2')


@cached_dataclass
class VKQuake2(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'vkquake2',
            'keys': {'exit': 'KEY_F10', 'save_state': 'KEY_F6', 'restore_state': 'KEY_F9'},
        }

    @property
    def execution_path(self) -> Path | None:
        return _ROM_DIR

    @cached_property
    def in_game_ratio(self) -> float:
        return 16 / 9 if self.resolution.width / self.resolution.height > ((16.0 / 9.0) - 0.1) else 4 / 3

    async def configure(self) -> Command:
        if not _SOURCE_DIR.exists():
            raise BatoceraException(f'Source directory {_SOURCE_DIR} does not exist.')

        shutil.copytree(_SOURCE_DIR, _ROM_DIR, dirs_exist_ok=True, copy_function=shutil.copy2)

        args: list[str | Path] = ['/userdata/roms/ports/quake2/quake2', '-datadir', '/userdata/roms/ports/quake2']

        if (directory := _game_directory(self.rom)) != 'baseq2':
            args.extend(['+set', 'game', directory])

        return Command(args, env={'SDL_JOYSTICK_HIDAPI': '0'})
