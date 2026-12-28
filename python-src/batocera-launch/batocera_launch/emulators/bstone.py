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
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import SAVES, SCREENSHOTS
from batocera_launch import Command, Emulator, HotkeysContext

_SAVES: Final = SAVES / 'bstone'


@cached_dataclass
class BStone(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'bstone',
            'keys': {
                'exit': 'KEY_F10',
                'save_state': 'KEY_F2',
                'restore_state': 'KEY_F3',
                'menu': 'KEY_ESC',
                'screenshot': 'KEY_F5',
            },
        }

    @cached_property
    def in_game_ratio(self) -> float:
        if self.config.get_bool('bstone_widescreen') or self.config.get_bool('bstone_ui_stretched'):
            return 16 / 9

        return 4 / 3

    async def configure(self) -> Command:
        # the game does not create these
        _SAVES.mkdir(parents=True, exist_ok=True)
        (SCREENSHOTS / 'bstone').mkdir(parents=True, exist_ok=True)

        # everything used to be saved beside the folder, as bstonebstone_*
        for old in SAVES.glob('bstonebstone_*'):
            new = _SAVES / old.name.removeprefix('bstone')
            if not new.exists():
                shutil.move(old, new)

        rom_dir = self.rom.parent

        filename_to_flag = {
            'audiohed.bs1': '--aog_sw',
            'audiohed.bs6': '--aog',
            'audiohed.vsi': '--ps',
        }

        version_flags: set[str] = set()
        for file in rom_dir.iterdir():
            if file.is_file() and (version_flag := filename_to_flag.get(file.name.lower())) is not None:
                version_flags.add(version_flag)

        return Command(
            [
                '/usr/bin/bstone',
                '--profile_dir',
                _SAVES,
                '--data_dir',
                rom_dir,
                # the game refuses several of them, without any it asks which one to play
                *(version_flags if len(version_flags) == 1 else ()),
                '--vid_width',
                str(self.resolution.width),
                '--vid_height',
                str(self.resolution.height),
                # options win over the game's own configuration file
                '--vid_is_widescreen',
                self.config.get_bool('bstone_widescreen', return_values=('1', '0')),
                '--vid_is_vsync',
                self.config.get_bool('bstone_vsync', True, return_values=('1', '0')),
                '--vid_is_ui_stretched',
                self.config.get_bool('bstone_ui_stretched', return_values=('1', '0')),
            ],
            env={'SDL_JOYSTICK_HIDAPI': '0'},
        )
