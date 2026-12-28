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

import re

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import CONFIGS
from batocera_launch import Command, Emulator, HotkeysContext


@cached_dataclass
class Taradino(Emulator):
    needs_sdl_game_controller_config = True

    @staticmethod
    def _enable_gamepad() -> None:
        # older versions wrote this switched off, and nothing else maps the pad
        for config in (CONFIGS / 'taradino').glob('*/config.rot'):
            content = config.read_bytes()
            updated = re.sub(rb'(?m)^(JoystickEnabled[ \t]+)0\b', rb'\g<1>1', content)
            if updated != content:
                config.write_bytes(updated)

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'taradino',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        self._enable_gamepad()

        return Command(
            ['taradino'],
            env={
                'XDG_DATA_HOME': CONFIGS,
                'XDG_DATA_DIRS': '/userdata/roms/ports/rott',
                'SDL_VIDEODRIVER': 'x11',
            },
        )
