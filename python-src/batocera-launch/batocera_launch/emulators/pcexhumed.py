from __future__ import annotations

from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

from .eduke32 import check_launch_file, resolve_launch_args

# Options whose value must be a full path. The others are only looked up in the search paths, i.e. below the
# launch file's folder.
_PATH_OPTIONS: Final = frozenset({'-g', '-j'})


@cached_dataclass
class Pcexhumed(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'pcexhumed',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        # .pcexhumed files hold PCExhumed arguments. An empty file plays the game.
        check_launch_file(self.rom, '.pcexhumed')

        return Command(
            ['pcexhumed', '-j', self.rom.parent, *resolve_launch_args(self.rom, _PATH_OPTIONS)],
            env={'SDL_JOYSTICK_HIDAPI': '0'},
        )
