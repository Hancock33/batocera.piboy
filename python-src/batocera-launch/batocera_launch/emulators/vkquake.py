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

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

_MISSION_PACKS = {'hipnotic', 'rogue'}

if TYPE_CHECKING:
    from pathlib import Path


@cached_dataclass
class VKQuake(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'vkquake',
            'keys': {'exit': 'KEY_F10', 'save_state': 'KEY_F6', 'restore_state': 'KEY_F9'},
        }

    @cached_property
    def in_game_ratio(self) -> float:
        return 16 / 9 if self.resolution.width / self.resolution.height > ((16.0 / 9.0) - 0.1) else 4 / 3

    @cached_property
    def game_directory(self) -> str:
        # .quake files hold the game folder, e.g. hipnotic. Empty files fall back to the file name.
        lines = self.rom.read_text(encoding='utf-8').splitlines() if self.rom.is_file() else []
        directory = lines[0].strip().strip('/').lower() if lines else ''

        if directory and '/' not in directory and directory not in {'.', '..'}:
            return directory

        name = self.rom.name.lower()
        if 'scourge' in name:
            return 'hipnotic'
        if 'dissolution' in name:
            return 'rogue'
        return 'id1'

    async def configure(self) -> Command:
        args: list[str | Path] = ['/usr/bin/vkquake', '-basedir', '/userdata/roms/ports/quake1']

        directory = self.game_directory
        if directory in _MISSION_PACKS:
            args.append(f'-{directory}')
        elif directory != 'id1':
            args.extend(['-game', directory])

        return Command(args, env={'SDL_JOYSTICK_HIDAPI': '0'})
