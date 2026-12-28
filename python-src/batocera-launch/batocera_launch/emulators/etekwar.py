from __future__ import annotations

from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import CONFIGS
from batocera_launch import Command, Emulator, HotkeysContext

from .eduke32 import check_launch_file, resolve_launch_args

_CONFIG_DIR: Final = CONFIGS / 'tekwar'
_INI: Final = _CONFIG_DIR / 'tekwar.ini'


@cached_dataclass
class Etekwar(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'etekwar',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        _CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        _INI.unlink(missing_ok=True)
        _INI.write_text(
            'fullscreen = 1\n'
            f'xdim = {self.resolution.width}\n'
            f'ydim = {self.resolution.height}\n'
            'renderer = 3\n'
            'music = 1\n'
            'mouse = 1\n'
            'joystick = 1\n'
            # the game sends the keys below for the buttons
            'joystickbutton1 = -1\n'
            'joystickbutton2 = -1\n'
            'joystickbutton3 = -1\n'
            'joystickbutton4 = -1\n'
            'keyforward = C8\n'
            'keybackward = D0\n'
            'keyturnleft = CB\n'
            'keyturnright = CD\n'
            'keyrun = 2A\n'
            'keystrafe = 38\n'
            'keyfire = 1D\n'
            'keyuse = 39\n'
            'keyjump = 2D\n'
            'keycrouch = 2E\n'
            'keylookup = C9\n'
            'keylookdown = D1\n'
            'keystrafeleft = 33\n'
            'keystraferight = 34\n'
            'keymap = 20\n'
            'keyzoomin = 1A\n'
            'keyzoomout = 1B\n'
            'keychat = 32\n'
            'keyconsole = 45\n',
            encoding='ascii',
        )

        # .etekwar files hold extra eTekWar arguments. The game data is always read from roms/ports/etekwar.
        check_launch_file(self.rom, '.etekwar')

        return Command(['etekwar', *resolve_launch_args(self.rom, frozenset())])
