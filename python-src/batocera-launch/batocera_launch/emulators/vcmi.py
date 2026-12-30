from __future__ import annotations

import logging
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

_logger = logging.getLogger(__name__)

_DATA: Final = ROMS / 'ports' / 'vcmi'
_LIBRARY_PATH: Final = '/lib:/usr/lib:/usr/lib/vcmi:/usr/lib/vcmi/AI'


@cached_dataclass
class Vcmi(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'vcmiclient',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    def _move_outdated_mod(self) -> None:
        # The vcmi mod is built in. A copy from version 1.5 or older hides it,
        # and the game stops because its fonts are missing.
        mod = _DATA / 'Mods' / 'vcmi'
        if not (mod / 'mod.json').is_file() or (mod / 'Content').is_dir() or (mod / 'Content.zip').is_file():
            return

        backup = _DATA / 'old-vcmi-mod'
        number = 1
        while backup.exists():
            number += 1
            backup = _DATA / f'old-vcmi-mod-{number}'

        try:
            mod.rename(backup)
        except OSError as e:
            _logger.warning('Could not move the outdated %s: %s', mod, e)
        else:
            _logger.info('Moved the outdated %s to %s', mod, backup)

    async def configure(self) -> Command:
        self._move_outdated_mod()

        return Command(
            ['vcmiclient'],
            env={'LD_LIBRARY_PATH': _LIBRARY_PATH},
        )
