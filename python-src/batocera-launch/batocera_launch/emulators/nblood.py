from __future__ import annotations

from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

from .eduke32 import check_launch_file, resolve_launch_args

# Options whose value is a file or folder.
_PATH_OPTIONS: Final = frozenset({'-ini', '-g', '-x', '-h', '-j'})


@cached_dataclass
class Nblood(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'nblood',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        # .nblood files hold NBlood arguments, e.g. -ini "CRYPTIC.INI". An empty file plays Blood.
        check_launch_file(self.rom, '.nblood')

        return Command(
            ['nblood', f'-j={self.rom.parent}', *resolve_launch_args(self.rom, _PATH_OPTIONS)],
            env={'SDL_JOYSTICK_HIDAPI': '0'},
        )
