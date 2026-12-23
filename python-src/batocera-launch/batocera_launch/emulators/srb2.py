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
        # The game reads the gamepads itself, but expects the first one and the button order of an Xbox pad
        args: list[str] = []

        for controller in self.controllers[:2]:
            suffix = '' if controller.player_number == 1 else '2'
            args += [f'+use_gamepad{suffix}', str(controller.index + 1)]

            start = controller.inputs.get('start')
            if controller.player_number == 1 and start is not None and start.type == 'button':
                args += ['+setcontrol', 'systemmenu', f'joy{int(start.id) + 1}']

        return args

    async def configure(self) -> Command:
        if not _CONFIG.exists():
            _CONFIG.parent.mkdir(parents=True, exist_ok=True)
            _CONFIG.write_text(_DEFAULT_CONFIG, encoding='utf-8')

        return Command(
            ['srb2', self.rom, *self._gamepad_args()],
            env={'SRB2WADDIR': _DATA},
        )
