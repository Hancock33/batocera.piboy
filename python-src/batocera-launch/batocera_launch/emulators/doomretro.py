from __future__ import annotations

import shlex
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import HOME, ROMS, SAVES
from batocera_launch import Command, Emulator, HotkeysContext
from batocera_launch.fs.move import move_files

_DOOMRETRO_BIN: Final = Path('/usr/bin/doomretro')
_WAD_DIR: Final = ROMS / 'ports' / 'doom'


@cached_dataclass
class Doomretro(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'doomretro',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4'], 'save_state': 'KEY_F6', 'restore_state': 'KEY_F9'},
        }

    async def configure(self) -> Command:
        # one folder per WAD, which used to be beside the settings
        move_files(HOME / '.config' / 'doomretro' / 'savegames', SAVES / 'doomretro', '**/*')

        args: list[str | Path] = [_DOOMRETRO_BIN]

        if self.rom.suffix in {'.uzdoom', '.uwad'}:
            args.extend(shlex.split(self.rom.read_text()))
        elif self.rom.suffix.lower() == '.wad':
            args.extend(['-iwad', self.rom])
        else:
            # -iwad only takes .wad files. A file on its own can be .iwad or .pwad, and the game
            # looks for the IWAD that a PWAD needs in the same folder.
            args.append(self.rom)

        return Command(
            args,
            env={
                'DOOMWADDIR': _WAD_DIR,
            },
        )
