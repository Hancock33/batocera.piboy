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
from typing import TYPE_CHECKING, Final, Literal

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS, SAVES
from batocera_launch_libretro import Core

if TYPE_CHECKING:
    from pathlib import Path

    from batocera_launch import Controller, LibretroConfig


# Replacement music, named after the game's music lumps, e.g. game-musics/D_E1M1.mp3.
_MUSIC_DIR: Final = ROMS / 'ports' / 'doom' / 'game-musics'
# Only DOOM and DOOM II use these tracks. TNT, Plutonia, Chex Quest and Freedoom reuse the names for other songs.
_MUSIC_GAMES: Final = frozenset({'doom', 'doom1', 'doomu', 'doom1_shareware', 'doom2'})
_MUS_LINE: Final = re.compile(r'^#?\s*(mus_\S+)\s')


def _update_music_config(config_file: Path, tracks: dict[str, Path], /) -> None:
    lines = config_file.read_text(encoding='latin-1').splitlines() if config_file.exists() else []
    lines = [line for line in lines if not ((match := _MUS_LINE.match(line)) and match.group(1) in tracks)]
    lines.extend(f'{name:<26}"{path}"' for name, path in sorted(tracks.items()))
    config_file.parent.mkdir(parents=True, exist_ok=True)
    config_file.write_text('\n'.join(lines) + '\n', encoding='latin-1')


@cached_dataclass
class Prboom(Core):
    @cached_property
    def player1_device_type(self) -> str | None:
        return self.config.get_str('prboom_controller1') or '1'

    def get_analog_mode(self, controller: Controller, /) -> Literal['0', '1']:
        if controller.player_number == 1 and (controller1 := self.config.get('prboom_controller1')):
            return '0' if controller1 != '1' else '1'

        return super().get_analog_mode(controller)

    def generate_special_configs(self) -> None:
        super().generate_special_configs()

        # Point each music lump at its mp3 in game-musics, so prboom plays the replacement soundtrack.
        if self.rom.stem.lower() not in _MUSIC_GAMES or not _MUSIC_DIR.is_dir():
            return

        tracks = {
            f'mus_{track.stem[2:].lower()}': track
            for track in _MUSIC_DIR.iterdir()
            if track.suffix.lower() == '.mp3' and track.stem.upper().startswith('D_') and len(track.stem) <= 8
        }
        if tracks:
            _update_music_config(SAVES / 'prboom' / self.rom.stem / 'prboom.cfg', tracks)

    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # Internal resolution
        core_options.set_from_config('prboom-resolution', 'prboom-resolution', default='320x200')
