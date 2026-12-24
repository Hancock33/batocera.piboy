from __future__ import annotations

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext


@cached_dataclass
class Spacecadetpinball(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'SpaceCadetPinball',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @cached_property
    def in_game_ratio(self) -> float:
        # the size of the table and its side panel, scaled uniformly
        return 600 / 416

    async def configure(self) -> Command:
        return Command(
            ['SpaceCadetPinball', '--fullscreen'],
            env={'SDL_JOYSTICK_HIDAPI': '0'},
        )
