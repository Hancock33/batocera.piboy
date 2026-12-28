from __future__ import annotations

from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import HOME, ROMS, SAVES
from batocera_launch import Command, Emulator, HotkeysContext
from batocera_launch.fs.move import move_files

_DATA: Final = ROMS / 'ports' / 'nukem2'
_SAVES: Final = SAVES / 'nukem2'
# SDL_GetPrefPath("lethal-guitar", "Rigel Engine"), below XDG_DATA_HOME
_PROFILE_DIR: Final = 'lethal-guitar/Rigel Engine'


@cached_dataclass
class Nukem2(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'nukem2',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        # the profile holds the saved games and the settings together
        move_files(HOME / '.local' / 'share' / _PROFILE_DIR, _SAVES / _PROFILE_DIR, '**/*')

        return Command(['RigelEngine', _DATA], env={'XDG_DATA_HOME': _SAVES})
