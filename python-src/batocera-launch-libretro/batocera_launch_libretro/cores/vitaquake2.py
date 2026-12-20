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

from typing import TYPE_CHECKING, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch_libretro import Core

if TYPE_CHECKING:
    from pathlib import Path

    from batocera_launch import LibretroConfig


_NAME_FALLBACKS: Final = (
    ('reckoning', 'xatrix'),
    ('zaero', 'zaero'),
    ('zero', 'rogue'),
    ('destruction', 'smd'),
)


def _game_directory(rom: Path) -> str:
    # .quake2 files hold the game folder, e.g. xatrix. Empty files fall back to the file name.
    lines = rom.read_text(encoding='utf-8').splitlines() if rom.is_file() else []
    directory = lines[0].strip().strip('/').lower() if lines else ''

    if directory and '/' not in directory and directory not in {'.', '..'}:
        return directory

    name = rom.name.lower()
    return next((folder for word, folder in _NAME_FALLBACKS if word in name), 'baseq2')


# Mission packs that have their own core.
_MISSION_CORES: Final = {'xatrix', 'rogue', 'zaero'}


@cached_dataclass
class Vitaquake2(Core):
    @cached_property
    def _mission(self) -> tuple[str, Path]:
        # vitaquake2 - each mission pack has its own core. Other folders play on the base core.
        directory = _game_directory(self.config.rom)
        core = f'vitaquake2-{directory}' if directory in _MISSION_CORES else self.emulator.core

        return core, ROMS / 'ports' / 'quake2' / directory / 'pak0.pak'

    @cached_property
    def library_prefix(self) -> str:
        return self._mission[0]

    @cached_property
    def rom_argument(self) -> str | Path | None:
        return self._mission[1]

    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # Display
        core_options.set_from_config('vitaquakeii_renderer', default='opengl')
        core_options.set_from_config('vitaquakeii_resolution', default='960x544')
        core_options.set_from_config('vitaquakeii_framerate', default='auto')
        core_options.set_from_config('vitaquakeii_gl_modulate', default='2.0')
        core_options.set_from_config('vitaquakeii_gl_texture_filtering', default='nearest_hq')
        core_options.set_from_config('vitaquakeii_gl_shadows', default='disabled')
        core_options.set_from_config('vitaquakeii_gl_hud_scale', default='0.50')
        core_options.set_from_config('vitaquakeii_sw_truecolor_sky', default='enabled')
        core_options.set_from_config('vitaquakeii_sw_colored_lighting', default='enabled')
        core_options.set_from_config('vitaquakeii_sw_dithered_filtering', default='disabled')
        core_options.set_from_config('vitaquakeii_cin_force43', default='enabled')

        # Audio
        core_options.set_from_config('vitaquakeii_cdaudio_enabled', default='enabled')
        core_options.set_from_config('vitaquakeii_sound_samplerate', default='auto')

        # Controls
        core_options.set_from_config('vitaquakeii_cl_run', default='disabled')
        core_options.set_from_config('vitaquakeii_invert_y_axis', default='enabled')
        core_options.set_from_config('vitaquakeii_mouse_sensitivity', default='3.0')
        core_options.set_from_config('vitaquakeii_analog_deadzone', default='15')
        core_options.set_from_config('vitaquakeii_rumble', default='disabled')

        # Game Options
        core_options.set_from_config('vitaquakeii_hand', default='right')
        core_options.set_from_config('vitaquakeii_xhair', default='cross')
        core_options.set_from_config('vitaquakeii_aimfix', default='disabled')
        core_options.set_from_config('vitaquakeii_gl_xflip', default='disabled')
