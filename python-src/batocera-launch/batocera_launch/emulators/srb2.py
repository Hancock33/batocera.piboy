from __future__ import annotations

import re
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

            buttons = tuple(
                input.id if (input := controller.inputs.get(name)) is not None and input.type == 'button' else None
                for name in ('y', 'x')
            )
            args += self._spin_args(controller.player_number, buttons)

        return args

    @staticmethod
    def _spin_args(player: int, buttons: tuple[str | None, ...], /) -> list[str]:
        # Pads number the left and top face buttons in either order. Spin belongs on the left one
        # and custom2 on the top one, but leave them alone once the player has changed them
        if buttons not in (('2', '3'), ('3', '2')):
            return []

        command, prefix = ('setcontrol', 'joy') if player == 1 else ('setcontrol2', 'sec_joy')
        config = _CONFIG.read_text(encoding='utf-8', errors='replace').lower() if _CONFIG.exists() else ''
        keys = {'spin': ['lshift'], 'custom2': ['x']} if player == 1 else {'spin': [], 'custom2': []}
        current = {'spin': [f'{prefix}3'], 'custom2': [f'{prefix}4']}

        for control in keys:
            if match := re.search(rf'^{command} "{control}" (.*)$', config, re.MULTILINE):
                names = [name for name in re.findall(r'"([^"]*)"', match[1]) if name != 'key0']
                keys[control] = [name for name in names if not name.startswith(prefix)]
                current[control] = [name for name in names if name.startswith(prefix)]

        if sorted(current.values()) != [[f'{prefix}3'], [f'{prefix}4']] or any(
            name.startswith(('+', '-')) for names in keys.values() for name in names
        ):
            return []

        args: list[str] = []
        for control, button in zip(keys, buttons, strict=True):
            args += [f'+{command}', control, *keys[control], f'{prefix}{int(button or 0) + 1}']

        return args

    async def configure(self) -> Command:
        if not _CONFIG.exists():
            _CONFIG.parent.mkdir(parents=True, exist_ok=True)
            _CONFIG.write_text(_DEFAULT_CONFIG, encoding='utf-8')

        return Command(
            ['srb2', self.rom, *self._gamepad_args()],
            env={'SRB2WADDIR': _DATA},
        )
