from __future__ import annotations

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

_DATA: Final = ROMS / 'ports' / 'avp'
# holds the shaders folder, which the game looks for in its working directory
_SHARE: Final = Path('/usr/share/avp')


@cached_dataclass
class Avp(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'avp',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @property
    def execution_path(self) -> Path | None:
        return _SHARE

    @cached_property
    def in_game_ratio(self) -> float:
        return 16 / 9

    async def configure(self) -> Command:
        return Command(
            ['avp', '-f', '-p', f'{_DATA}/'],
            env={'SDL_JOYSTICK_HIDAPI': '0'},
        )
