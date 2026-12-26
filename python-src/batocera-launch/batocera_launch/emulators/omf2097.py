from __future__ import annotations

import re
import shutil
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import HOME, ROMS
from batocera_launch import Command, Emulator, HotkeysContext

_OMF_BIN: Final = Path('/usr/bin/openomf')
_OMF_SRC: Final = Path('/usr/share/games/openomf')
_OMF_DST: Final = ROMS / 'ports' / 'omf2097'
# SDL_GetPrefPath('', 'OpenOMF')
_OMF_CONFIG: Final = HOME / '.local' / 'share' / 'OpenOMF' / 'openomf.conf'


@cached_dataclass
class Omf2097(Emulator):
    needs_sdl_game_controller_config = True

    @staticmethod
    def _ensure_config() -> None:
        (_OMF_DST / 'resources').mkdir(parents=True, exist_ok=True)
        (_OMF_DST / 'shaders').mkdir(parents=True, exist_ok=True)
        shutil.copytree(_OMF_SRC / 'resources', _OMF_DST / 'resources', dirs_exist_ok=True)
        shutil.copytree(_OMF_SRC / 'shaders', _OMF_DST / 'shaders', dirs_exist_ok=True)
        shutil.copy(_OMF_BIN, _OMF_DST / 'openomf')

    @staticmethod
    def _enable_gamepads() -> None:
        # older versions saved the keyboard for both players, without a pad the game still uses it
        if not _OMF_CONFIG.is_file():
            return
        content = _OMF_CONFIG.read_bytes()
        updated = content
        for player in (b'1', b'2'):
            if re.search(rb'(?m)^\s*joy_name' + player + rb'\s*=\s*"?None"?\s*$', content):
                updated = re.sub(rb'(?m)^(\s*ctrl_type' + player + rb'\s*=\s*)0\b', rb'\g<1>1', updated)
        if updated != content:
            _OMF_CONFIG.write_bytes(updated)

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'omf2097',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        self._ensure_config()
        self._enable_gamepads()

        return Command(
            [_OMF_DST / 'openomf'],
            env={
                'OPENOMF_RESOURCE_PATH': _OMF_DST,
            },
        )
