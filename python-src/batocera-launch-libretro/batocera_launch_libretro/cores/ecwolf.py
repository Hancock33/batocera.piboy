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

import logging
from itertools import pairwise
from shlex import split
from typing import TYPE_CHECKING, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch_libretro import RACore

if TYPE_CHECKING:
    from pathlib import Path

    from batocera_launch import LibretroConfig

_logger = logging.getLogger(__name__)

# The core reads the game folder from the loaded file's directory and the
# data set from its extension, so any of these files identifies a game.
_DATA_STEMS: Final = ('vswap', 'gamemaps', 'maphead', 'vgagraph', 'audiohed')
_EXTENSION_PRIORITY: Final = ('wl6', 'sod', 'n3d', 'sdm', 'wl1')


def _find_data_file(directory: Path, extension: str | None) -> Path | None:
    candidates = [entry for entry in directory.iterdir() if entry.is_file() and entry.stem.lower() in _DATA_STEMS]
    if extension is not None:
        candidates = [entry for entry in candidates if entry.suffix[1:].lower() == extension.lower()]

    def rank(entry: Path) -> tuple[int, int, str]:
        suffix = entry.suffix[1:].lower()
        ext_rank = _EXTENSION_PRIORITY.index(suffix) if suffix in _EXTENSION_PRIORITY else len(_EXTENSION_PRIORITY)
        return ext_rank, _DATA_STEMS.index(entry.stem.lower()), entry.name

    return min(candidates, key=rank, default=None)


@cached_dataclass
class Ecwolf(RACore):
    @cached_property
    def _resolved_rom(self) -> Path:
        rom = self.config.rom
        if rom.suffix.lower() != '.ecwolf' or not rom.is_file():
            return rom

        # Same format the standalone ecwolf launcher accepts: an optional
        # data directory, then ecwolf arguments (--data <ext>, --file <pk3>).
        args = split(rom.read_text())
        directory = rom.parent
        if args and not args[0].startswith('--'):
            directory = directory / args.pop(0)

        extension: str | None = None
        extra_file: str | None = None
        for option, value in pairwise(args):
            if option == '--data':
                extension = value
            elif option == '--file':
                extra_file = value

        if extra_file is not None and extension is None and (directory / extra_file).is_file():
            return directory / extra_file

        if directory.is_dir() and (data_file := _find_data_file(directory, extension)) is not None:
            return data_file

        _logger.error('ecwolf: no game data found for %s in %s', rom, directory)
        return rom

    @cached_property
    def rom_argument(self) -> str | Path | None:
        return self._resolved_rom

    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # Display
        core_options.set_from_config('ecwolf-resolution', default='320x200')
        core_options.set_from_config('ecwolf-fps', default='35')
        core_options.set_from_config('ecwolf-aspect', default='auto')
        core_options.set_from_config('ecwolf-viewsize', default='20')
        core_options.set_from_config('ecwolf-palette', default='rgb565')
        # Audio
        core_options.set_from_config('ecwolf-music-volume', default='20')
        core_options.set_from_config('ecwolf-digi-volume', default='20')
        core_options.set_from_config('ecwolf-adlib-volume', default='20')
        core_options.set_from_config('ecwolf-speaker-volume', default='20')
        core_options.set_from_config('ecwolf-effects-priority', default='digi-adlib-speaker')
        # Controls
        core_options.set_from_config('ecwolf-alwaysrun', default='disabled')
        core_options.set_from_config('ecwolf-analog-deadzone', default='15%')
        core_options.set_from_config('ecwolf-analog-move-sensitivity', default='20')
        core_options.set_from_config('ecwolf-analog-turn-sensitivity', default='20')
        core_options.set_from_config('ecwolf-mouse-turn-sensitivity', default='10')
        # Game Options
        core_options.set_from_config('ecwolf-am-overlay', default='off')
        core_options.set_from_config('ecwolf-am-rotate', default='off')
        core_options.set_from_config('ecwolf-am-drawtexturedwalls', default='enabled')
        core_options.set_from_config('ecwolf-am-drawtexturedfloors', default='disabled')
        core_options.set_from_config('ecwolf-am-texturedoverlay', default='disabled')
        core_options.set_from_config('ecwolf-am-showratios', default='disabled')
        core_options.set_from_config('ecwolf-am-pause', default='enabled')
        core_options.set_from_config('ecwolf-panx-adjustment', default='5')
        core_options.set_from_config('ecwolf-pany-adjustment', default='5')
        core_options.set_from_config('ecwolf-invulnerability', default='disabled')
        # Advanced Options
        core_options.set_from_config('ecwolf-memstore', default='disabled')
        core_options.set_from_config('ecwolf-preload-digisounds', default='enabled')
