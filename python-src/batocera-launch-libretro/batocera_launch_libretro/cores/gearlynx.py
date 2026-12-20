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
class Gearlynx(RACore):
    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # System
        core_options.set_from_config('gearlynx_console_type', default='Auto')
        core_options.set_from_config('gearlynx_eeprom_type', default='Auto')
        core_options.set_from_config('gearlynx_cartridge_hardware', default='Auto')
        core_options.set_from_config('gearlynx_legacy_sprite_renderer', default='Disabled')

        # Display
        core_options.set_from_config('gearlynx_aspect_ratio', default='1:1 PAR')
        core_options.set_from_config('gearlynx_rotation', default='Auto')
        core_options.set_from_config('gearlynx_select_rotation', default='Disabled')

        # Audio
        core_options.set_from_config('gearlynx_lowpass_filter', default='3500')
        core_options.set_from_config('gearlynx_audio_ch0_volume', default='100')
        core_options.set_from_config('gearlynx_audio_ch1_volume', default='100')
        core_options.set_from_config('gearlynx_audio_ch2_volume', default='100')
        core_options.set_from_config('gearlynx_audio_ch3_volume', default='100')

        # Controls
        core_options.set_from_config('gearlynx_up_down_allowed', default='Disabled')

        # Game Options
        core_options.set_from_config('gearlynx_link_enable', default='Disabled')
        core_options.set_from_config('gearlynx_link_players', default='2')
        core_options.set_from_config('gearlynx_link_placement', default='Grid')
        core_options.set_from_config('gearlynx_link_switch', default='Disabled')
        core_options.set_from_config('gearlynx_link_screen', default='All Screens')
        core_options.set_from_config('gearlynx_link_audio', default='Screen 1')
