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
from batocera_common.paths import SAVES
from batocera_launch import Command, Emulator, HotkeysContext

if TYPE_CHECKING:
    from pathlib import Path


@cached_dataclass
class EasyRPG(Emulator):
    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'easyrpg',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'menu': 'KEY_F1',
                'pause': 'KEY_ESC',
                'save_state': 'KEY_F11',
                'fastforward': 'KEY_F',
            },
        }

    @cached_property
    def saves_dir(self) -> Path:
        return SAVES / 'easyrpg' / self.rom.name

    async def configure(self) -> Command:
        args: list[str | Path] = ['easyrpg-player']

        if self.config.show_fps:
            args.append('--show-fps')

        if self.config.get_bool('testplay'):
            args.append('--test-play')

        encoding = self.config.get_str('encoding', 'auto')
        args.extend(['--encoding', 'auto' if encoding == 'autodetect' else encoding])

        self.saves_dir.mkdir(parents=True, exist_ok=True)
        args.extend(['--save-path', self.saves_dir])

        args.extend(['--project-path', self.rom])

        return Command(args)
