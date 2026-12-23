from __future__ import annotations

from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import CONFIGS, ROMS, SCREENSHOTS
from batocera_launch import Command, Emulator, HotkeysContext

_DATA: Final = ROMS / 'ports' / 'srb2'
_CONFIG: Final = CONFIGS / '.srb2' / 'config.cfg'

# The game fills in everything else with its own defaults
_DEFAULT_CONFIG: Final = f"""\
execversion "50"
tutorialprompt "Off"
screenshot_option "CUSTOM"
screenshot_folder "{SCREENSHOTS}"
"""


@cached_dataclass
class Srb2(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'srb2',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    def _gamepad_args(self) -> list[str]:
        slots = range(1, 3)
        pads = {c.player_number: c.index + 1 for c in self.controllers if c.player_number in slots}
        spare = (pad for pad in slots if pad not in pads.values())
        args: list[str] = []

        # The game refuses a gamepad that another player holds, so release them all first
        for slot in slots:
            args += [f'+use_gamepad{slot if slot > 1 else ""}', '0']

        # A player left at 0 could not use a gamepad plugged in later, so give them an unused number
        for slot in slots:
            args += [f'+use_gamepad{slot if slot > 1 else ""}', str(pads[slot] if slot in pads else next(spare))]

        return args

    async def configure(self) -> Command:
        if not _CONFIG.exists():
            _CONFIG.parent.mkdir(parents=True, exist_ok=True)
            _CONFIG.write_text(_DEFAULT_CONFIG, encoding='utf-8')

        return Command(
            ['srb2', self.rom, *self._gamepad_args()],
            env={'SRB2WADDIR': _DATA},
        )
