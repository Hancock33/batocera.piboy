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
class Opencdi(RACore):
    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # opencdi_* settings belong to the standalone emulator, so the core's live under opencdi_core_*
        # System
        core_options.set_from_config('opencdi_autoplay', 'opencdi_core_autoplay', default='on')
        core_options.set_from_config('opencdi_dvc', 'opencdi_core_dvc', default='auto')
        core_options.set_from_config('opencdi_mono4', 'opencdi_core_mono4', default='off')
        core_options.set_from_config('opencdi_region', 'opencdi_core_region', default='auto')
        core_options.set_from_config('opencdi_nvram_mode', 'opencdi_core_nvram_mode', default='per_game')
        # Video
        core_options.set_from_config('opencdi_deinterlace', 'opencdi_core_deinterlace', default='off')
        core_options.set_from_config('opencdi_video_levels', 'opencdi_core_video_levels', default='studio')
        core_options.set_from_config('opencdi_crosshair', 'opencdi_core_crosshair', default='off')
