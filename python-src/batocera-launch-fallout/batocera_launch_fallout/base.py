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

import shutil
from pathlib import Path
from typing import ClassVar

from batocera_common.configparser import CaseSensitiveConfigParser
from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext


@cached_dataclass
class FalloutBase(Emulator):
    needs_sdl_game_controller_config = True

    CONFIG_FILE_NAME: ClassVar[str]
    INI_FILE_NAME: ClassVar[str]
    EXE_NAME: ClassVar[str]

    SOUND_PATH: ClassVar[str]
    CONFIG_PREFIX: ClassVar[str]

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'fallout1' if self.system == 'fallout1-ce' else 'fallout2',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'menu': 'KEY_ESC',
                'pause': 'KEY_ESC',
                'save_state': 'KEY_F6',
                'restore_state': 'KEY_F7',
            },
        }

    @cached_property
    def in_game_ratio(self) -> float:
        # The game renders at the resolution written below, so its picture always fills the screen
        return self.resolution.width / self.resolution.height

    @property
    def execution_path(self) -> Path:
        return self.rom.parent

    @cached_property
    def config_file_path(self) -> Path:
        return self.config_dir / self.CONFIG_FILE_NAME

    @cached_property
    def src_config_file_path(self) -> Path:
        return self.rom.parent / self.CONFIG_FILE_NAME

    @cached_property
    def ini_file_path(self) -> Path:
        return self.config_dir / self.INI_FILE_NAME

    @cached_property
    def src_ini_file_path(self) -> Path:
        return self.rom.parent / self.INI_FILE_NAME

    @property
    def needs_mouse(self) -> bool:
        return True

    def _modify_config_file(self, cfg: CaseSensitiveConfigParser, /) -> None:
        pass

    def _set_option(
        self, cfg: CaseSensitiveConfigParser, section: str, key: str, default: str, *, keep_existing: bool
    ) -> None:
        value = self.config.get_str(f'{self.CONFIG_PREFIX}_{key}')
        if value is None:
            # Not chosen in the menu: keep what the player set in the game
            if keep_existing and cfg.has_option(section, key):
                return
            value = default
        cfg.set(section, key, value)

    async def configure(self) -> Command:
        self.config_dir.mkdir(parents=True, exist_ok=True)

        ROM_BIN_FILE = self.rom.parent / self.EXE_NAME
        SRC_BIN_FILE = Path('/usr/bin') / self.EXE_NAME

        # Copy the installed binary to the rom directory, keeping its date to notice when it was replaced
        # (exFAT only stores even seconds)
        if not ROM_BIN_FILE.exists() or abs(SRC_BIN_FILE.stat().st_mtime - ROM_BIN_FILE.stat().st_mtime) > 2:
            shutil.copy2(SRC_BIN_FILE, ROM_BIN_FILE)

        has_config = self.config_file_path.exists()

        # Copy cfg file to the config directory
        if not has_config and self.src_config_file_path.exists():
            shutil.copy(self.src_config_file_path, self.config_file_path)

        # Now copy the ini file to the config directory
        if not self.ini_file_path.exists() and self.src_ini_file_path.exists():
            shutil.copy(self.src_ini_file_path, self.ini_file_path)

        ## Configure

        ## CFG Configuration
        # The files may come from any localised release, latin-1 passes every byte through unchanged
        cfg = CaseSensitiveConfigParser(interpolation=None)
        if (
            self.config_file_path.exists()
            and not cfg.read_or_reset(self.config_file_path, encoding='latin-1')
            and self.src_config_file_path.exists()
        ):
            # start again from the game's own file
            cfg.read(self.src_config_file_path, encoding='latin-1')

        if not cfg.has_section('debug'):
            cfg.add_section('debug')
        if not cfg.has_section('preferences'):
            cfg.add_section('preferences')
        if not cfg.has_section('sound'):
            cfg.add_section('sound')
        if not cfg.has_section('system'):
            cfg.add_section('system')

        # fix linux path issues
        cfg.set('sound', 'music_path1', self.SOUND_PATH)
        cfg.set('sound', 'music_path2', self.SOUND_PATH)

        self._modify_config_file(cfg)

        self._set_option(cfg, 'preferences', 'game_difficulty', '1', keep_existing=has_config)
        self._set_option(cfg, 'preferences', 'combat_difficulty', '1', keep_existing=has_config)
        self._set_option(cfg, 'preferences', 'violence_level', '2', keep_existing=has_config)
        self._set_option(cfg, 'preferences', 'subtitles', '0', keep_existing=has_config)
        self._set_option(cfg, 'system', 'language', 'english', keep_existing=has_config)

        with self.config_file_path.open('w', encoding='latin-1') as configfile:
            cfg.write(configfile)

        ## INI Configuration
        ini = CaseSensitiveConfigParser(interpolation=None)
        if (
            self.ini_file_path.exists()
            and not ini.read_or_reset(self.ini_file_path, encoding='latin-1')
            and self.src_ini_file_path.exists()
        ):
            ini.read(self.src_ini_file_path, encoding='latin-1')

        # [MAIN]
        if not ini.has_section('MAIN'):
            ini.add_section('MAIN')

        # Note: This will increase the minimum resolution from 640x480 to 1280x960.
        ini.set('MAIN', 'SCALE_2X', '1' if self.resolution.width >= 1280 and self.resolution.height >= 960 else '0')
        ini.set('MAIN', 'SCR_WIDTH', f'{self.resolution.width}')
        ini.set('MAIN', 'SCR_HEIGHT', f'{self.resolution.height}')

        # fullscreen
        ini.set('MAIN', 'WINDOWED', '0')

        with self.ini_file_path.open('w', encoding='latin-1') as configfile:
            ini.write(configfile)

        return Command([ROM_BIN_FILE])
