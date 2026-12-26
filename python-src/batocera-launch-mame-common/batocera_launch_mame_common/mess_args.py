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
from typing import TYPE_CHECKING, Final

from batocera_common.paths import BIOS, ROMS

if TYPE_CHECKING:
    from batocera_launch import Rom, SystemConfig

    from .mess_system_info import MessSystemInfo

_logger: Final = logging.getLogger(__name__)

SOFT_LIST_DIR: Final = Path('/var/run/mame_software')

# Software lists whose software is a folder of the system's rom folder
_SUBDIR_SOFT_LISTS: Final = {'mac_hdd', 'bbc_hdd', 'cdi', 'archimedes_hdd', 'fmtowns_cd'}
_MAC_FLOPPY_DISKS: Final = {'macos3', 'macos608', 'macos701', 'macos75'}
_APPLE2_HARD_DISK_EXTENSIONS: Final = {'.hdv', '.2mg', '.chd', '.iso', '.bin', '.cue'}

# Systems with several media: the media of some extensions, and the one of the other extensions
_MEDIA_BY_EXTENSION: Final[dict[str, tuple[dict[str, str], str]]] = {
    'adam': ({'.ddp': 'cass1', '.dsk': 'flop1'}, 'cart1'),
    'coco': ({'.cas': 'cass', '.dsk': 'flop1'}, 'cart'),
    'dragon64': ({'.cas': 'cass', '.dsk': 'flop1'}, 'cart'),
    'sc3000': ({'.cas': 'cass', '.wav': 'cass', '.bit': 'cass'}, 'cart'),
    'segaai': ({'.cas': 'cass', '.wav': 'cass', '.flac': 'cass'}, 'card'),
    'mc10': ({'.rom': 'cart'}, 'cass'),
}


def is_subdir_soft_list(soft_list: str, /) -> bool:
    return soft_list in _SUBDIR_SOFT_LISTS


def get_soft_list(config: SystemConfig, system_name: str, rom: Rom, /) -> str:
    """Return the software list to use, empty when there is none."""
    soft_list = config.get_str('softList', 'none')

    if soft_list and soft_list != 'none':
        return soft_list

    # Auto softlist for FM Towns if there is a zip that matches the folder name
    # Used for games that require a CD and floppy to both be inserted
    if system_name == 'fmtowns' and (ROMS / 'fmtowns' / f'{rom.parent.name}.zip').exists():
        return 'fmtowns_cd'

    return ''


def set_up_soft_list(soft_list: str, rom: Rom, /) -> str:
    """Link the roms of a software list into SOFT_LIST_DIR.

    Returns the name of the software to start.
    """
    SOFT_LIST_DIR.mkdir(parents=True, exist_ok=True)

    for path in SOFT_LIST_DIR.iterdir():
        if path.is_symlink():
            path.unlink()
        elif path.is_dir():
            shutil.rmtree(path)

    if is_subdir_soft_list(soft_list):
        (SOFT_LIST_DIR / soft_list).symlink_to(rom.parent.parent, target_is_directory=True)
        return rom.parent.name

    (SOFT_LIST_DIR / soft_list).symlink_to(rom.parent, target_is_directory=True)
    return rom.stem


def get_mess_control_type(config: SystemConfig, system_name: str, mess_model: str, /) -> str:
    """Return the special controller plugged into the system, 'none' when there is none."""
    if system_name == 'bbcmicro':
        return config.get_str('sticktype', 'none')

    if system_name == 'apple2':
        game_io = config.get_str('gameio', 'none')

        if game_io == 'joyport' and mess_model != 'apple2p':
            _logger.debug('Joyport joystick is only compatible with Apple II Plus')
            return 'none'

        return game_io

    return 'none'


def _get_mac_args(config: SystemConfig, mess_model: str, ram_size: int, /) -> list[str]:
    args: list[str] = []

    if mess_model == 'maclc3':
        args.extend(['-ramsize', f'{4 if ram_size == 2 else min(ram_size, 80)}M'])

    if mess_model == 'maciix':
        args.extend(['-ramsize', f'{64 if ram_size == 48 else ram_size}M'])

        image_slot = config.get_str('imagereader', 'nba')
        if image_slot != 'disabled':
            args.extend([f'-{image_slot}', 'image'])

    return args


def get_mess_system_args(
    config: SystemConfig,
    system_name: str,
    rom: Rom,
    mess_model: str,
    soft_list: str,
    /,
    *,
    ti99_32kram: bool,
) -> list[str]:
    """Return the arguments for the slots and the memory of the system.

    ti99_32kram is the default of the option of the same name.
    """
    args: list[str] = []
    control_type = get_mess_control_type(config, system_name, mess_model)

    match system_name:
        case 'ti99':
            # 32k RAM expansion & speech modules
            args.extend(['-ioport', 'peb'])
            if config.get_bool('ti99_32kram', ti99_32kram):
                args.extend(['-ioport:peb:slot2', '32kmem'])
            if config.get_bool('ti99_speech', True):
                args.extend(['-ioport:peb:slot3', 'speechadapter'])
        case 'laser310':
            # Memory Expansion & Joystick
            args.extend(['-io', 'joystick', '-mem', config.get_str('memslot', 'laser_64k')])
        case 'bbcmicro':
            if control_type != 'none':
                args.extend(['-analogue', control_type])
        case 'enterprise':
            args.extend(['-exp', 'exdos'])
        case 'cgenie':
            # floppy controller
            if config.get_str('altromtype', '').startswith('flop') or soft_list == 'cgenie_flop_rom':
                args.extend(['-exp', 'floppy'])
        case 'apple2':
            # only add SD/IDE control if a hard drive image is provided
            if rom.suffix.lower() in _APPLE2_HARD_DISK_EXTENSIONS:
                args.extend(['-sl7', 'cffa202'])
            if control_type != 'none':
                args.extend(['-gameio', control_type])
        case _:
            pass

    if ram_size := config.get_int('ramsize'):
        if system_name == 'macintosh':
            args.extend(_get_mac_args(config, mess_model, ram_size))
        else:
            args.extend(['-ramsize', f'{ram_size}M'])

    return args


def _get_apple2gs_media_type(rom: Rom, /) -> str:
    rom_extension = rom.suffix.lower()
    is_zip = rom_extension == '.zip'

    if is_zip:
        with zipfile.ZipFile(rom, 'r') as zip_file:
            file_list = zip_file.namelist()
            if len(file_list) == 1:
                rom_extension = Path(file_list[0]).suffix.lower()

    # 5.25" images are at most 140 KB, anything bigger is a 3.5" disk
    if rom_extension in {'.2mg', '.2img', '.img', '.image'} or (not is_zip and rom.stat().st_size > 143360):
        return 'flop3'

    return 'flop1'


def _get_media_type(
    config: SystemConfig, system_name: str, rom: Rom, mess_system: MessSystemInfo, mess_model: str, /
) -> str:
    alt_rom_type = config.get_str('altromtype', '')

    if system_name == 'macintosh':
        # floppy 1 holds the boot disk
        if config.get_str('bootdisk', '') in _MAC_FLOPPY_DISKS and alt_rom_type in {'', 'flop1'}:
            return 'flop2'

        return alt_rom_type or mess_system.rom_type

    if alt_rom_type:
        # Only one drive on FMTMarty
        return 'flop' if mess_model == 'fmtmarty' and alt_rom_type == 'flop1' else alt_rom_type

    if system_name == 'apple2gs':
        return _get_apple2gs_media_type(rom)

    if system_name in _MEDIA_BY_EXTENSION:
        media_types, default = _MEDIA_BY_EXTENSION[system_name]
        return media_types.get(rom.suffix.lower(), default)

    return mess_system.rom_type


def get_mess_media_args(
    config: SystemConfig, system_name: str, rom: Rom, mess_system: MessSystemInfo, mess_model: str, /
) -> list[str | Path]:
    """Return the arguments that insert the rom, and the boot disk of a Macintosh."""
    args: list[str | Path] = []

    if system_name == 'macintosh' and (boot_disk := config.get_str('bootdisk', '')):
        if boot_disk in _MAC_FLOPPY_DISKS:
            args.extend(['-flop1', BIOS / f'{boot_disk}.img'])
        else:
            args.extend(['-hard', BIOS / f'{boot_disk}.chd'])

    args.extend([f'-{_get_media_type(config, system_name, rom, mess_system, mess_model)}', rom])

    return args


def get_blank_disk_args(
    config: SystemConfig, system_name: str, mess_model: str, target_disk: Path, /
) -> list[str | Path]:
    """Create target_disk if needed, and return the arguments that insert it into the free drive."""
    # Only FM Towns has a blank disk image
    if system_name != 'fmtowns' or not config.get_bool('addblankdisk'):
        return []

    if not target_disk.exists():
        target_disk.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2('/usr/share/mame/blank.fmtowns', target_disk)

    # drive 2, or drive 1 if drive 2 is selected manually or FM Towns Marty
    if mess_model == 'fmtmarty':
        return ['-flop', target_disk]

    return ['-flop1' if config.get_str('altromtype', '') == 'flop2' else '-flop2', target_disk]
