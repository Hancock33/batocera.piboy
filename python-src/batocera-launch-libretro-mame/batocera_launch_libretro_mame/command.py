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
import shutil
from pathlib import Path

from batocera_common.dataclasses import cached_dataclass
from batocera_common.paths import BIOS
from batocera_launch.paths import USER_DECORATIONS
from batocera_launch_mame_common import (
    SOFT_LIST_DIR,
    MessSystemInfo,
    get_atom_autorun_command,
    get_autorun_command,
    get_blank_disk_args,
    get_mess_media_args,
    get_mess_system_args,
    get_soft_list,
    set_up_coin_limit,
    set_up_soft_list,
)
from batocera_launch_mame_common.paths import MAME_BIN_DIR

from .base import MAMEBase

_logger = logging.getLogger(__name__)


def _quote(value: str | Path, /) -> str:
    return f'"{value}"'


def _set_up_hash_file(bios_dir: Path, soft_list: str, /) -> None:
    hash_dir = bios_dir / 'hash'
    hash_dir.mkdir(parents=True, exist_ok=True)

    for file in hash_dir.iterdir():
        if file.suffix == '.xml':
            file.unlink()

    shutil.copy2(MAME_BIN_DIR / 'hash' / f'{soft_list}.xml', hash_dir / f'{soft_list}.xml')


@cached_dataclass
class MAMECommand(MAMEBase):
    def __get_autorun_command(
        self,
        mess_system: MessSystemInfo,
        alt_rom_type: str | None,
        soft_list: str,
        /,
    ) -> tuple[str, int]:
        if self.system == 'atom':
            return get_atom_autorun_command(self.rom, mess_system, alt_rom_type, soft_list, autorun_delay=2)

        return get_autorun_command(self.config_dir, self.system, self.rom, mess_system, alt_rom_type, soft_list)

    def __build_command_line(self) -> list[str]:
        command_line: list[str | Path] = []

        if self.is_arcade:
            self.cfg_path.mkdir(parents=True, exist_ok=True)

            if self.system == 'vis':
                command_line.extend(['vis', '-cdrom', _quote(self.rom)])
            else:
                command_line.append(self.rom.stem)

            command_line.extend(['-cfg_directory', _quote(self.cfg_path)])
            command_line.extend(['-rompath', _quote(f'{self.rom.parent};{self.bios_dir};{BIOS}')])

            plugins_to_load: list[str] = []
            if self.config.get_bool('hiscoreplugin', True):
                plugins_to_load.append('hiscore')
            if self.config.get_bool('coindropplugin'):
                plugins_to_load.append('coindrop')
            if set_up_coin_limit(self.config, self.saves_dir / 'plugins'):
                plugins_to_load.append('coinlimit')
            if self.config.get_bool('offscreenreload'):
                plugins_to_load.append('offscreenreload')
            if plugins_to_load:
                command_line.extend(['-plugins', '-plugin', ','.join(plugins_to_load)])
        else:
            assert self.mess_system_info is not None

            mess_system = self.mess_system_info

            soft_list = get_soft_list(self.config, self.system, self.rom)

            command_line.append(self.mess_model)

            command_line.extend(
                get_mess_system_args(self.config, self.system, self.rom, self.mess_model, soft_list, ti99_32kram=False)
            )

            alt_rom_type = self.config.get_str('altromtype')

            if soft_list:
                _set_up_hash_file(self.bios_dir, soft_list)
                command_line.append(set_up_soft_list(soft_list, self.rom))
                command_line.extend(['-rompath', _quote(f'{SOFT_LIST_DIR};{BIOS}')])
                command_line.extend(['-swpath', _quote(SOFT_LIST_DIR)])
                if self.config.es_settings.get_str('LogLevel') == 'debug':
                    command_line.append('-verbose')
            else:
                media_args = get_mess_media_args(self.config, self.system, self.rom, mess_system, self.mess_model)
                media_args.extend(
                    get_blank_disk_args(
                        self.config,
                        self.system,
                        self.mess_model,
                        self.saves_dir / self.system / f'{self.rom.stem}.fmtowns',
                    )
                )
                command_line.extend(_quote(arg) if isinstance(arg, Path) else arg for arg in media_args)
                command_line.extend(['-rompath', _quote(f'{self.rom.parent};{BIOS}')])

            if self.config.get_bool('enableui', True):
                command_line.append('-ui_active')

            self.cfg_path.mkdir(parents=True, exist_ok=True)
            command_line.extend(['-cfg_directory', _quote(self.cfg_path)])

            # lr-mame does NOT support multiple ini paths
            ini_dir = self.saves_dir / 'mame' / 'ini'
            ini_dir.mkdir(parents=True, exist_ok=True)
            ini_file = ini_dir / 'batocera.ini'
            ini_file.unlink(missing_ok=True)

            command_line.extend(['-inipath', _quote(ini_dir)])

            autorun_command, autorun_delay = self.__get_autorun_command(mess_system, alt_rom_type, soft_list)
            if autorun_command:
                if autorun_command.startswith("'"):
                    autorun_command = autorun_command.replace("'", '')
                ini_file.write_text(
                    f'autoboot_command          {autorun_command}\nautoboot_delay            {autorun_delay}'
                )

        # Art paths - lr-mame displays artwork in the game area and not in the bezel area,
        # so using regular MAME artwork + shaders is not recommended.
        # By default, will ignore standalone MAME's art paths.
        if self.config.core != 'same_cdi':
            if self.config.get_bool('sharemameart', True):
                art_path = f'{MAME_BIN_DIR / "artwork"};{BIOS / "lr-mame" / "artwork"};{self.bios_dir / "artwork"};{USER_DECORATIONS}'
            else:
                art_path = f'{MAME_BIN_DIR / "artwork"};{BIOS / "lr-mame" / "artwork"}'
            if self.system != 'ti99':
                command_line.extend(['-artpath', _quote(art_path)])

        # Artwork crop - default to On for lr-mame
        if 'artworkcrop' not in self.config:
            if self.system not in {'pdp1', 'vgmplay', 'ti99'}:
                command_line.append('-artwork_crop')
        elif self.config.get_bool('artworkcrop'):
            command_line.append('-artwork_crop')

        if self.system != 'ti99':
            command_line.extend(['-pluginspath', _quote(f'{MAME_BIN_DIR / "plugins"};{self.saves_dir / "plugins"}')])
            command_line.extend(['-homepath', self.saves_dir / 'plugins'])
        if self.system not in {'gamecom', 'ti99'}:
            command_line.extend(['-samplepath', self.bios_dir / 'samples'])

        (self.saves_dir / 'plugins').mkdir(parents=True, exist_ok=True)
        (self.bios_dir / 'samples').mkdir(parents=True, exist_ok=True)

        return [str(item) for item in command_line]

    def write_cmd_file(self) -> None:
        cmd_dir = self.cmd_filename.parent
        cmd_dir.mkdir(parents=True, exist_ok=True)
        for file in cmd_dir.iterdir():
            if file.suffix == '.cmd':
                file.unlink()

        default_custom_cmd = Path(f'{self.rom}.cmd')
        if default_custom_cmd.is_file():
            shutil.copyfile(default_custom_cmd, self.cmd_filename)
        else:
            self.cmd_filename.write_text(' '.join(self.__build_command_line()))
