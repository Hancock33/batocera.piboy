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
import zipfile
from pathlib import Path
from typing import Final

from batocera_common.configparser import CaseSensitiveRawConfigParser
from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import BIOS, CONFIGS, SAVES
from batocera_launch import Command, Emulator, HotkeysContext

_logger = logging.getLogger(__name__)

FSUAE_CONFIG_DIR: Final = CONFIGS / 'fs-uae'
FSUAE_BIOS_DIR: Final = BIOS / 'amiga'
FSUAE_SAVES: Final = SAVES / 'amiga'

_TEMP_DIR: Final = Path('/tmp/fsuae')

_CD_MODELS: Final = ('CD32', 'CDTV')
_DISK_EXTENSIONS: Final = ('.ipf', '.adf', '.dms', '.adz')
# files FS-UAE starts by itself, without a configuration from us
_STANDALONE_EXTENSIONS: Final = ('.lha', '.uae')
# the size of the core's disk swap list
_MAX_SWAP_DISKS: Final = 20


def _floppies_from_rom(rom: Path, /) -> list[Path]:
    # from one file (x1.zip), get the list of all existing files with the same extension +
    # last char (as number) suffix, e.g. "/path/toto0.zip" -> [toto0.zip, toto1.zip, toto2.zip]
    if not rom.stem[-1:].isdigit():
        return [rom]

    fileprefix = rom.stem[:-1]  # path without the number
    floppies: list[Path] = []

    # special case for 0 as numbering can start at 1
    zero_file = rom.with_name(f'{fileprefix}0{rom.suffix}')
    if zero_file.is_file():
        floppies.append(zero_file)

    n = 1
    while (floppy := rom.with_name(f'{fileprefix}{n}{rom.suffix}')).is_file():
        floppies.append(floppy)
        n += 1

    if rom not in floppies:
        return [rom]

    return floppies


def _file_prefix(rom: Path, /) -> str:
    if not rom.stem[-1:].isdigit():
        return rom.stem
    return rom.stem[:-1]


def _write_settings() -> None:
    # Settings.ini also holds what the user changed in the FS-UAE UI, so only add our BIOS folder
    settings_file = FSUAE_CONFIG_DIR / 'Settings.ini'
    settings = CaseSensitiveRawConfigParser()
    settings.read_or_reset(settings_file, encoding='utf-8')
    if not settings.has_section('settings'):
        settings.add_section('settings')

    folders = [folder for folder in settings.get('settings', 'rom_folders', fallback='').split(';') if folder]
    if str(FSUAE_BIOS_DIR) not in folders:
        settings.set('settings', 'rom_folders', ';'.join([*folders, str(FSUAE_BIOS_DIR)]))
        with settings_file.open('w', encoding='utf-8') as f:
            settings.write(f)


@cached_dataclass
class Fsuae(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'fsuae',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_Q'], 'menu': 'KEY_F12', 'pause': ['KEY_LEFTALT', 'KEY_P']},
        }

    @cached_property
    def _game_saves_dir(self) -> Path:
        return FSUAE_SAVES / self.core / _file_prefix(self.rom)

    def _get_media(self) -> list[Path]:
        if self.rom.suffix.lower() == '.zip':
            with zipfile.ZipFile(self.rom) as zf:
                disk_names = [name for name in zf.namelist() if name.lower().endswith(_DISK_EXTENSIONS)]
                _logger.debug('Amount of disks in zip %s', len(disk_names))
                if len(disk_names) > 1:
                    # multidisk ZIP: extract it
                    shutil.rmtree(_TEMP_DIR, ignore_errors=True)
                    return [Path(zf.extract(name, _TEMP_DIR)) for name in disk_names]

        return _floppies_from_rom(self.rom)

    def _writable_disk(self, disk: Path, /) -> Path:
        # FS-UAE writes to the disk images themselves: give it copies, to keep the roms as they are
        if disk.suffix.lower() != '.adf':
            return disk

        copy = self._game_saves_dir / disk.name
        if not copy.exists():
            copy.parent.mkdir(parents=True, exist_ok=True)
            partial = copy.with_name(f'{copy.name}.tmp')
            shutil.copyfile(disk, partial)
            partial.replace(copy)
        return copy

    def _write_config(self) -> Path:
        options: list[tuple[str, str | Path]] = []

        if self.core in _CD_MODELS:
            nvram_dir = FSUAE_SAVES / self.core
            nvram_dir.mkdir(parents=True, exist_ok=True)
            options.append(('flash_file', nvram_dir / f'{self.core.lower()}.nvr'))
            # the comma ends the path: options can follow it
            options.append(('cdimage0', f'{self._get_media()[0]},'))
        else:
            disks = [self._writable_disk(disk) for disk in self._get_media()]
            options.extend((f'floppy{n}', disk) for n, disk in enumerate(disks[:2]))
            options.extend((f'diskimage{n}', disk) for n, disk in enumerate(disks[:_MAX_SWAP_DISKS]))

        config_file = FSUAE_CONFIG_DIR / 'batocera.fs-uae'
        with config_file.open('w', encoding='utf-8') as f:
            f.write(f'[fs-uae]\nversion = 5\namiga_model = {self.core}\n\n[uae]\n')
            f.writelines(f'{key} = {value}\n' for key, value in options)
        return config_file

    async def configure(self) -> Command:
        FSUAE_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        _write_settings()

        file = self.rom if self.rom.suffix.lower() in _STANDALONE_EXTENSIONS else self._write_config()

        return Command(['/usr/bin/fs-uae', '--fullscreen', f'--base-dir={FSUAE_CONFIG_DIR}', file])
