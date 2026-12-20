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
from batocera_launch_libretro import Core, GLOverrideMixin

if TYPE_CHECKING:
    from pathlib import Path

    from batocera_launch import LibretroConfig


@cached_dataclass
class Boom3(GLOverrideMixin, Core):
    @cached_property
    def _resolved_rom(self) -> Path:
        with self.config.rom.open() as file:
            first_line = file.readline().strip()

        return self.config.rom.parent / first_line

    @cached_property
    def rom_argument(self) -> str | Path | None:
        return self._resolved_rom

    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # System
        core_options.set_from_config('doom_game', default='auto')
        core_options.set_from_config('doom_machine_spec', default='auto')

        # Display
        if (resolution := self.config.get('doom_resolution')) is not None:
            core_options.set('doom_resolution', resolution)
        core_options.set_from_config('doom_framerate', default='auto')
        core_options.set_from_config('doom_unlocked_framerate', default='interpolation')
        core_options.set_from_config('doom_shadow_smoothing', default='disabled')
        core_options.set_from_config('doom_static_shadows', default='enabled')

        # Audio
        core_options.set_from_config('doom_sound_samplerate', default='auto')

        # Controls
        core_options.set_from_config('doom_invert_y_axis', default='enabled')
