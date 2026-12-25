from __future__ import annotations

from typing import TYPE_CHECKING, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

if TYPE_CHECKING:
    from pathlib import Path

_ROM_DIR: Final = ROMS / 'ports' / 'awgl'

# Game versions, detected from the rom name; each one has its own data directory.
_VERSIONS: Final = ('15th', '20th', '3DO', 'Amiga', 'Atari', 'DOS', 'Win31')

_LANGUAGES: Final = ('us', 'fr', 'de', 'es', 'it')
_ENGINE_OPTIONS: Final[dict[str, tuple[str, ...]]] = {
    'render': ('original', 'software', 'gl'),
    'audio': ('original', 'remastered'),
    'difficulty': ('easy', 'normal', 'hard'),
}
# The engine looks for these in its working directory.
_MT32_ROMS: Final = ('CM32L_CONTROL.ROM', 'CM32L_PCM.ROM')
_FULLSCREEN_FLAGS: Final[dict[str, str]] = {'stretched': '--fullscreen', 'wide': '--fullscreen-ar'}


@cached_dataclass
class Awgl(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'awgl',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @property
    def execution_path(self) -> Path | None:
        return _ROM_DIR

    @cached_property
    def in_game_ratio(self) -> float:
        # the default fullscreen mode stretches the picture over the whole screen
        return 16 / 10 if self.config.get_str('awgl_fullscreen') == 'wide' else 16 / 9

    async def configure(self) -> Command:
        args: list[str | Path] = ['awgl']

        for version in _VERSIONS:
            if version in self.rom.stem:
                args.append(f'--datapath={_ROM_DIR / version}')
                # without the roms, the sound effects handed to the MT-32 emulation are silent
                if version == 'DOS' and all((_ROM_DIR / name).is_file() for name in _MT32_ROMS):
                    args.append('--mt32')

        args.append(_FULLSCREEN_FLAGS.get(self.config.get_str('awgl_fullscreen') or '', '--fullscreen'))

        # the engine defaults to French
        language = self.config.get_str('awgl_language')
        args.append(f'--language={language if language in _LANGUAGES else "us"}')

        # left alone, the engine picks the renderer that suits the version, remastered sound and normal difficulty
        for option, choices in _ENGINE_OPTIONS.items():
            if (value := self.config.get_str(f'awgl_{option}')) in choices:
                args.append(f'--{option}={value}')

        # EGA screen mode for DOS
        if self.config.get_str('awgl_egados') == 'enabled':
            args.append('--ega-palette')

        return Command(args, env={'SDL_AUTO_UPDATE_JOYSTICKS': '0'})
