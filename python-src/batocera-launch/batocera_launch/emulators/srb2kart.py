from __future__ import annotations

from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

_DATA: Final = ROMS / 'ports' / 'srb2kart'


@cached_dataclass
class Srb2kart(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'srb2kart',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    def _gamepad_args(self) -> list[str]:
        slots = range(1, 5)
        pads = {c.player_number: c.index + 1 for c in self.controllers if c.player_number in slots}
        spare = (pad for pad in slots if pad not in pads.values())
        args: list[str] = []

        # The game refuses a gamepad that another player holds, so release them all first
        for slot in slots:
            args += [f'+use_joystick{slot if slot > 1 else ""}', '0']

        # A player left at 0 could not use a gamepad plugged in later, so give them an unused number
        for slot in slots:
            args += [f'+use_joystick{slot if slot > 1 else ""}', str(pads[slot] if slot in pads else next(spare))]

        return args

    async def configure(self) -> Command:
        return Command(
            ['srb2kart', self.rom, *self._gamepad_args()],
            env={'SRB2WADDIR': _DATA},
        )
