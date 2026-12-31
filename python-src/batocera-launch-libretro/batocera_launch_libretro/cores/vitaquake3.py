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

import shlex
from typing import TYPE_CHECKING

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch_libretro import Core, GLOverrideMixin

if TYPE_CHECKING:
    from pathlib import Path

    from batocera_launch import LibretroConfig

_QUAKE3_DIR = ROMS / 'ports' / 'quake3'


@cached_dataclass
class Vitaquake3(GLOverrideMixin, Core):
    @cached_property
    def rom_argument(self) -> str | Path | None:
        rom = self.config.rom
        if rom.suffix.lower() != '.quake3':
            return rom

        # .quake3 files hold the launch arguments, e.g. +set fs_game "missionpack".
        # The core picks the game from the folder of the pk3 it is given.
        game = 'baseq3'
        args = shlex.split(rom.read_text(encoding='utf-8').strip())
        for index, arg in enumerate(args[:-2]):
            if arg == '+set' and args[index + 1] == 'fs_game':
                game = args[index + 2]
                break

        return _QUAKE3_DIR / game / 'pak0.pk3'

    @property
    def rewind_buffer_size(self) -> int:
        # RetroArch records nothing when a whole state does not fit, and these are 24 to 96 MB
        return 256

    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # Display
        core_options.set_from_config('vitaquakeiii_resolution', default='960x544')
        core_options.set_from_config('vitaquakeiii_framerate', default='auto')
        core_options.set_from_config('vitaquakeiii_wide', default='enabled')
        core_options.set_from_config('vitaquakeiii_overbrights', default='enabled')
        core_options.set_from_config('vitaquakeiii_shadows', default='low')
        core_options.set_from_config('vitaquakeiii_filter', default='bilinear')

        # Audio
        core_options.set_from_config('vitaquakeiii_audio_samplerate', default='auto')

        # Controls
        core_options.set_from_config('vitaquakeiii_invert_y_axis', default='enabled')

        # Game Options
        core_options.set_from_config('vitaquakeiii_pickups', default='disabled')
        core_options.set_from_config('vitaquakeiii_weapon', default='enabled')
        core_options.set_from_config('vitaquakeiii_strict_paks', default='disabled')
