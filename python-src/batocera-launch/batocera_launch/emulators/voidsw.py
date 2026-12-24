from __future__ import annotations

from typing import TYPE_CHECKING, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

from .eduke32 import check_launch_file, resolve_launch_args

# Options whose value is a file or folder. VoidSW only reads the value when it is joined to the option.
_PATH_OPTIONS: Final = frozenset({'-g', '-h', '-j', '-mh'})

if TYPE_CHECKING:
    from pathlib import Path


@cached_dataclass
class Voidsw(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'voidsw',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @property
    def execution_path(self) -> Path | None:
        return self.rom.parent

    async def configure(self) -> Command:
        # .voidsw files hold VoidSW arguments, e.g. -addon1 for Wanton Destruction. An empty file plays Shadow Warrior.
        check_launch_file(self.rom, '.voidsw')

        args: list[str | Path] = ['voidsw', f'-j{self.rom.parent}']
        file_args = iter(resolve_launch_args(self.rom, _PATH_OPTIONS))
        for arg in file_args:
            args.append(f'{arg}{next(file_args, "")}' if str(arg).lower() in _PATH_OPTIONS else arg)

        return Command(args, env={'SDL_JOYSTICK_HIDAPI': '0'})
