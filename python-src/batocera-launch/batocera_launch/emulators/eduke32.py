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
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import CONFIGS, SAVES
from batocera_launch import BatoceraException, Command, Emulator, HotkeysContext

_EDUKE32_BIN: Final = 'eduke32'

# eduke32 options whose value is a file or folder.
_PATH_OPTIONS: Final = frozenset({'-gamegrp', '-g', '-grp', '-x', '-h', '-mx', '-mh', '-j', '-game_dir', '-rts'})
_GROUP_OPTIONS: Final = frozenset({'-g', '-grp'})


def _rts_file(grp: Path, /) -> Path | None:
    for suffix in ('.RTS', '.rts'):
        if (rts := grp.with_suffix(suffix)).is_file():
            return rts
    return None


def resolve_launch_args(rom: Path, path_options: frozenset[str], /) -> list[str | Path]:
    """Read the arguments in a Build engine launch file, e.g. -g "REDNECK.GRP" or -addon1.

    The value after each option in path_options is made absolute when it exists relative to the launch file's
    folder. An empty launch file gives no arguments.
    """
    lines = [line for line in rom.read_text(encoding='utf-8').splitlines() if line.strip()]
    tokens = shlex.split(' '.join(lines))

    args: list[str | Path] = []
    index = 0
    while index < len(tokens):
        option = tokens[index]
        args.append(option)
        index += 1

        if option.lower() in path_options and index < len(tokens):
            value = tokens[index]
            index += 1
            candidate = rom.parent / value
            args.append(candidate if candidate.exists() else value)

    return args


def check_launch_file(rom: Path, suffix: str, /) -> None:
    if rom.suffix.lower() != suffix:
        raise BatoceraException(f'{rom.name} is not a {suffix} launch file.')


def launch_file_args(rom: Path, /) -> list[str | Path]:
    """Build the command line from a .eduke32 or .ionfury launch file.

    The launch file holds eduke32 arguments, e.g. -gamegrp "Duke Nukem 3d/DUKE3D.GRP" -g "Duke Nukem 3d/ADDON.GRP".
    Paths that exist relative to the roms folder are made absolute, except for the main group, which is given by
    name with its folder as a search path. Without -game_dir, the game folder is the folder of the last add-on
    group, else of the main group, so the add-on's CON and DEF files are found.
    """
    base_dir = rom.parent
    lines = [line for line in rom.read_text(encoding='utf-8').splitlines() if line.strip()]
    tokens = shlex.split(' '.join(lines))

    args: list[str | Path] = []
    game_grp: Path | None = None
    last_group: Path | None = None
    has_game_dir = False
    has_rts = False

    index = 0
    while index < len(tokens):
        option = tokens[index]
        args.append(option)
        index += 1

        if option.lower() not in _PATH_OPTIONS or index >= len(tokens):
            continue

        value: str | Path = tokens[index]
        index += 1
        if (candidate := base_dir / value).exists():
            value = candidate

        lowered = option.lower()
        if lowered == '-gamegrp' and isinstance(value, Path):
            # eduke32 compares this with the bare names of the GRP files in its search paths. A full path never
            # matches, and it then picks any known GRP, e.g. an add-on in the same folder.
            game_grp = value
            value = value.name
        elif lowered in _GROUP_OPTIONS and isinstance(value, Path):
            last_group = value
        elif lowered == '-game_dir':
            has_game_dir = True
        elif lowered == '-rts':
            has_rts = True

        args.append(value)

    if game_grp is not None:
        args[:0] = ['-j', game_grp.parent]

    if not has_game_dir and (folder_of := last_group or game_grp) is not None:
        args.extend(['-game_dir', folder_of.parent])

    if not has_rts and game_grp is not None and (rts := _rts_file(game_grp)) is not None:
        args.extend(['-rts', rts])

    return args


@cached_dataclass
class EDuke32(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'eduke32',
            'keys': {
                'exit': 'killall -9 eduke32',
                'menu': 'KEY_ESC',
                'pause': 'KEY_ESC',
                'save_state': 'KEY_F6',
                'restore_state': 'KEY_F9',
                'screenshot': 'KEY_F12',
            },
        }

    @cached_property
    def config_dir(self) -> Path:
        return CONFIGS / self.core

    @cached_property
    def saves_dir(self) -> Path:
        return SAVES / self.core

    async def configure(self) -> Command:
        self.config_dir.mkdir(parents=True, exist_ok=True)
        self.saves_dir.mkdir(parents=True, exist_ok=True)

        args: list[str | Path] = [_EDUKE32_BIN]

        check_launch_file(self.rom, '.eduke32')

        args.extend(launch_file_args(self.rom))

        if self.config.get_bool('nologo'):
            args.append('-nologo')

        return Command(args)
