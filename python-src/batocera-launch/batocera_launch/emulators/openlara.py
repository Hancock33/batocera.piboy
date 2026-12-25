from __future__ import annotations

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import CONFIGS
from batocera_launch import Command, Emulator, HotkeysContext
from batocera_launch.fs.move import move_files

_OPENLARA_BIN: Final = Path('/usr/bin/OpenLara')


@cached_dataclass
class Openlara(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'OpenLara',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @cached_property
    def in_game_ratio(self) -> float:
        # the picture fills the screen
        return self.resolution.width / self.resolution.height

    @property
    def execution_path(self) -> Path | None:
        # the game files are read from the working directory
        return self.rom.parent

    async def configure(self) -> Command:
        # saves and settings used to go to a misspelt folder
        move_files(CONFIGS / 'opernlara', CONFIGS / 'openlara', '**/*')

        return Command([_OPENLARA_BIN])
