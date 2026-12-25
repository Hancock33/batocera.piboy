from __future__ import annotations

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS, SAVES
from batocera_launch import Command, Emulator, HotkeysContext

_BERMUDA_BIN: Final = Path('/usr/bin/bermuda')
_DATA: Final = ROMS / 'ports' / 'bermuda'
_SAVES: Final = SAVES / 'bermuda'
_ASPECTS: Final[dict[str, str]] = {'0': '4:3', '1': '16:9'}


@cached_dataclass
class Bermuda(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'bermuda',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @cached_property
    def in_game_ratio(self) -> float:
        aspect = _ASPECTS.get(self.config.get_str('bermuda_aspect') or '')
        if aspect is None:
            # the same test as the engine
            return 16 / 9 if self.resolution.width / self.resolution.height >= 16 / 9 else 4 / 3
        return 16 / 9 if aspect == '16:9' else 4 / 3

    async def configure(self) -> Command:
        args: list[str | Path] = [
            _BERMUDA_BIN,
            f'--datapath={_DATA}',
            f'--musicpath={_DATA / "MUSIC"}',
            f'--savepath={_SAVES}',
            '--fullscreen',
        ]

        # left alone, the engine picks widescreen by itself on a 16:9 or wider screen
        aspect = _ASPECTS.get(self.config.get_str('bermuda_aspect') or '')
        if aspect is not None:
            args.append(f'--widescreen={aspect}')

        return Command(args, env={'SDL_JOYSTICK_HIDAPI': '0'})
