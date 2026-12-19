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
class Gearboy(RACore):
    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # System
        core_options.set_from_config('gearboy_model', default='Auto')
        core_options.set_from_config('gearboy_mapper', default='Auto')
        core_options.set_from_config('gearboy_sgb', default='Enabled')
        core_options.set_from_config('gearboy_sgb_all_games', default='Disabled')
        core_options.set_from_config('gearboy_sgb_border', default='Enabled')
        core_options.set_from_config('gearboy_bootrom_dmg', default='Disabled')
        core_options.set_from_config('gearboy_bootrom_gbc', default='Disabled')

        # Display
        core_options.set_from_config('gearboy_palette', default='Original')
        core_options.set_from_config('gearboy_color_correction', default='Disabled')
        core_options.set_from_config('gearboy_no_sprite_limit', default='Disabled')

        # Controls
        core_options.set_from_config('gearboy_up_down_allowed', default='Disabled')
        core_options.set_from_config('gearboy_tilt_source', default='Mouse')

        # Game Options
        core_options.set_from_config('gearboy_link_enable', default='Disabled')
        core_options.set_from_config('gearboy_link_placement', default='Horizontal')
        core_options.set_from_config('gearboy_link_switch', default='Disabled')
        core_options.set_from_config('gearboy_link_screen', default='Both Screens')
        core_options.set_from_config('gearboy_link_audio', default='Screen 1')
