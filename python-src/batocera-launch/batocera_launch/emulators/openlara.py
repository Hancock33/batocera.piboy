from __future__ import annotations

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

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
        return Command([_OPENLARA_BIN])
