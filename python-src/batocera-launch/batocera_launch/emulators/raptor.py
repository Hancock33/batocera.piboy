from __future__ import annotations

import re
import shutil
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import HOME, ROMS, SAVES
from batocera_launch import Command, Emulator, HotkeysContext
from batocera_launch.fs.move import move_files

# SDL_GetPrefPath("", "Raptor"), the only place the game looks for its settings
_CONFIG_DIR: Final = HOME / '.local' / 'share' / 'Raptor'
_SETUP_INI: Final = _CONFIG_DIR / 'SETUP.INI'
_DEFAULT_SETUP_INI: Final = Path('/usr/share/raptor/SETUP.INI')


def _set_setup_option(content: bytes, key: bytes, value: bytes, /) -> bytes:
    setting = key + b'=' + value
    updated, count = re.subn(rb'^' + key + rb'=[^\r\n]*', setting, content, flags=re.MULTILINE)
    if not count:
        section = rb'[Setup]\1' + setting + rb'\1'
        updated = re.sub(rb'^\[Setup\](\r?\n)', section, content, count=1, flags=re.MULTILINE)
    return updated


@cached_dataclass
class Raptor(Emulator):
    needs_sdl_game_controller_config = True

    def _write_config(self) -> None:
        _CONFIG_DIR.mkdir(parents=True, exist_ok=True)

        # the game prefers a lower case setup.ini
        setup_ini = _CONFIG_DIR / 'setup.ini'
        if not setup_ini.is_file():
            setup_ini = _SETUP_INI
            if not setup_ini.is_file():
                shutil.copyfile(_DEFAULT_SETUP_INI, setup_ini)

        content = setup_ini.read_bytes()

        # the text menu shown before the game, which the game turns on if the setting is missing
        updated = _set_setup_option(
            content, b'setup_menu', self.config.get_bool('raptor_setup_menu', return_values=(b'1', b'0'))
        )

        # The defaults ignore the pad. Only change them once, a later choice in the setup menu is kept.
        if not re.search(rb'^joy_ipt_MenuNew=1', content, flags=re.MULTILINE):
            updated = _set_setup_option(updated, b'Control', b'2')
            updated = _set_setup_option(updated, b'joy_ipt_MenuNew', b'1')

        if updated != content:
            setup_ini.write_bytes(updated)

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'raptor',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @property
    def execution_path(self) -> Path | None:
        return self.rom.parent

    async def configure(self) -> Command:
        self._write_config()
        # the pilots used to be saved beside the game data
        move_files(ROMS / 'ports' / 'raptor', SAVES / 'raptor', 'CHAR*.FIL')

        return Command(['raptor'])
