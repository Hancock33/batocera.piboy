from __future__ import annotations

from typing import TYPE_CHECKING, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

if TYPE_CHECKING:
    from pathlib import Path

# width of the picture for each aspect ratio (ga_aspect.h), the height is always 224
_WIDTHS: Final = {'4:3': 320, '16:10': 360, '16:9': 400}


@cached_dataclass
class GoldenAxe(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'goldenaxe',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @property
    def _aspect(self) -> str:
        aspect = self.config.get('goldenaxe_aspect', '4:3')
        return aspect if aspect in _WIDTHS else '4:3'

    @cached_property
    def in_game_ratio(self) -> float:
        return _WIDTHS[self._aspect] / 224

    @property
    def execution_path(self) -> Path | None:
        return self.rom.parent

    async def configure(self) -> Command:
        self.config_dir.mkdir(parents=True, exist_ok=True)
        self.saves_dir.mkdir(parents=True, exist_ok=True)

        return Command(
            [
                'goldenaxe',
                '--cfg',
                self.config_dir / 'goldenaxe.cfg',
                '--rom',
                self.rom,
                '--fullscreen',
                '--wide',
                self._aspect,
                self.config.get_bool('goldenaxe_integer_scale', return_values=('--no-stretch', '--stretch')),
            ],
            env={
                'GA_SAVE_DIR': self.saves_dir,
                'SDL_JOYSTICK_HIDAPI': '0',
            },
        )
