# This file is part of The Batocera Linux Distribution (https://batocera.org).
# Copyright (c) 2026 The Batocera Team.
#
# The Batocera Linux Distribution is free software: you can redistribute it
# and/or modify it under the terms of the GNU Lesser General Public License
# as published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# The Batocera Linux Distribution is distributed in the hope that it will be
# useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser
# General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with The Batocera Linux Distribution. If not, see
# <https://www.gnu.org/licenses/>.
#
# YOU MUST RETAIN THE LICENSE AND COPYRIGHT NOTICES ABOVE IN ANY
# REDISTRIBUTED VERSION OF THIS FILE.

from __future__ import annotations

import logging
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS, SCREENSHOTS
from batocera_launch import Command, Emulator, HotkeysContext

_logger = logging.getLogger(__name__)

_FONT_PATH: Final = Path('/usr/share/fonts/dejavu/DejaVuSans.ttf')

# The game's settings file is a Lua script, so the values below this line replace those above it
_SETTINGS_MARKER: Final = '-- Set by Batocera at every launch'

# Menu options, with the values for a new settings file
_MENU_SETTINGS: Final = {
    'ui_scale': ('cth_ui_scale', '1'),
    'use_new_graphics': ('cth_new_graphics', 'true'),
    'free_build_mode': ('cth_free_build_mode', 'false'),
    'play_intro': ('cth_play_intro', 'true'),
}

_ASSET_DIR_NAMES: Final = ['ANIMS', 'DATA', 'INTRO', 'LEVELS', 'QDATA']

_LANGUAGE_MAPPING: Final = {
    'en_US': 'en',
    'en_GB': 'en',
    'fr_FR': 'fr',
    'oc_FR': 'fr',
    'de_DE': 'de',
    'es_ES': 'es',
    'es_MX': 'es',
    'it_IT': 'it',
    'nl_NL': 'nl',
    'ru_RU': 'ru',
    'sv_SE': 'sv',
    'cs_CZ': 'cs',
    'da_DK': 'da',
    'el_GR': 'el',
    'fi_FI': 'fi',
    'pl_PL': 'pl',
    'hu_HU': 'hu',
    'pt_PT': 'pt',
    'pt_BR': 'br',
    'zh_CN': 'zh(s)',
    'zh_TW': 'zh(t)',
    'ko_KR': 'ko',
    'nb_NO': 'nb',
    'nn_NO': 'nb',
    'uk_UA': 'uk',
}


@cached_dataclass
class CorsixTH(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'corsixth',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'menu': ['KEY_RIGHTSHIFT', 'KEY_Q'],
                'reset': ['KEY_RIGHTSHIFT', 'KEY_F10'],
                'save_state': ['KEY_LEFTALT', 'KEY_LEFTSHIFT', 'KEY_S'],
                'restore_state': ['KEY_LEFTALT', 'KEY_LEFTSHIFT', 'KEY_L'],
            },
        }

    @cached_property
    def roms_dir(self) -> Path:
        return ROMS / 'ports' / 'themehospital'

    @cached_property
    def game_resolution(self) -> tuple[int, int]:
        width, height = self.config.get_str(
            'cth_resolution', f'{self.resolution.width}x{self.resolution.height}'
        ).split('x')
        return int(width), int(height)

    @cached_property
    def in_game_ratio(self) -> float:
        width, height = self.game_resolution
        return width / height

    async def configure(self) -> Command:
        self.config_dir.mkdir(parents=True, exist_ok=True)
        self.saves_dir.mkdir(parents=True, exist_ok=True)

        if not all((self.roms_dir / name).is_dir() for name in _ASSET_DIR_NAMES):
            _logger.error('ERROR: Game assets not installed. You can get them from the game Theme Hospital.')

        language = _LANGUAGE_MAPPING.get(self.config.get_str('system.language', 'en_US'), 'en')
        width, height = self.game_resolution

        config_file = self.config_dir / 'config.txt'
        # Keep what the player set in the game, without the lines added by the previous launch
        player_settings = ''
        if config_file.exists():
            player_settings = config_file.read_text(encoding='utf-8', errors='surrogateescape')
            player_settings = player_settings.partition(_SETTINGS_MARKER)[0].rstrip()

        settings = [
            'check_for_updates = false',
            f'theme_hospital_install = [[{self.roms_dir}]]',
            f'unicode_font = [[{_FONT_PATH}]]',
            f'savegames = [[{self.saves_dir}]]',
            f'screenshots = [[{SCREENSHOTS}]]',
            'fullscreen = true',
            f'width = {width}',
            f'height = {height}',
            f'language = [[{language}]]',
        ]

        for name, (option, default) in _MENU_SETTINGS.items():
            value = self.config.get_str(option)
            if value is None and not player_settings:
                value = default
            if value is not None:
                settings.append(f'{name} = {value}')

        if not player_settings:
            settings.append('player_name = [[PLAYER]]')

        music_dir = self.roms_dir / 'MP3'
        if music_dir.is_dir():
            settings.append(f'audio_music = [[{music_dir}]]')
        else:
            _logger.warning(
                'NOTICE: Audio & Music system loaded, but found no external background tracks. Missing MP3 folder'
            )
            # Forget the folder if an earlier launch set it, but keep one chosen in the game
            settings.append(f'if audio_music == [[{music_dir}]] then audio_music = nil end')

        config_file.write_text(
            '\n'.join([player_settings, _SETTINGS_MARKER, *settings, '']),
            encoding='utf-8',
            errors='surrogateescape',
        )

        return Command(['corsix-th', f'--config-file={config_file}'])
