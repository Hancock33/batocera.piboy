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

from batocera_common.dataclasses import cached_dataclass
from batocera_launch_libretro import RACore

if TYPE_CHECKING:
    from batocera_launch import LibretroConfig


@cached_dataclass
class Clownmdemu(RACore):
    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # Console
        core_options.set_from_config('clownmdemu_tv_standard', default='ntsc')
        core_options.set_from_config('clownmdemu_overseas_region', default='elsewhere')
        core_options.set_from_config('clownmdemu_input_protocol', default='standard')
        core_options.set_from_config('clownmdemu_cd_addon', default='disabled')

        # Video
        core_options.set_from_config('clownmdemu_tall_interlace_mode_2', default='disabled')
        core_options.set_from_config('clownmdemu_widescreen_tiles', default='0')

        # Audio
        core_options.set_from_config('clownmdemu_lowpass_filter', default='enabled')
        core_options.set_from_config('clownmdemu_ladder_effect', default='enabled')
