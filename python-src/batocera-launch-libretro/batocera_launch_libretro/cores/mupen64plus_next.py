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
from typing import TYPE_CHECKING, ClassVar, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import BIOS, ROMS
from batocera_launch_libretro import GLCoreOverrideMixin, RACore

from ._n64_core import N64ControllerRemapMixin

if TYPE_CHECKING:
    from batocera_launch import LibretroConfig

_logger = logging.getLogger(__name__)

_CARTRIDGE_SUFFIXES: Final = ('.z64', '.n64', '.v64')
_BLANK_CARTRIDGE: Final = Path('/var/run/mupen64plus-next/blank.z64')
_BLANK_CARTRIDGE_SIZE: Final = 1024 * 1024


def _write_blank_cartridge(path: Path, /) -> None:
    """Write a cartridge without a program, for the disks which do not need one.

    The core does not start without a cartridge, but it boots from the disk drive
    unless the media type in the header of the cartridge is C (cartridge and disk).
    """
    header = bytearray(0x40)
    header[0x00:0x04] = b'\x80\x37\x12\x40'
    header[0x20:0x34] = b'BLANK CARTRIDGE'.ljust(20)
    header[0x3B] = ord('N')  # media type: cartridge
    header[0x3E] = ord('J')  # region, the drive was only sold in Japan

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(header.ljust(_BLANK_CARTRIDGE_SIZE, b'\0'))


@cached_dataclass
class Mupen64PlusNext(GLCoreOverrideMixin, N64ControllerRemapMixin, RACore):
    force_slang_shaders: ClassVar = True
    n64_controller_option: ClassVar = 'mupen64plus'

    @property
    def rewind_buffer_size(self) -> int:
        # A state is 17 MB, the default only just holds one
        return 128

    @cached_property
    def _is_disk(self) -> bool:
        return self.rom.suffix.lower() == '.ndd'

    @cached_property
    def _disk_cartridge(self) -> Path | None:
        """The cartridge with the name of the disk: game.z64 for game.ndd or game.z64.ndd."""
        name = self.rom.stem.lower()
        names = [f'{name}{suffix}' for suffix in _CARTRIDGE_SUFFIXES]
        if name.endswith(_CARTRIDGE_SUFFIXES):
            names.insert(0, name)

        for directory in (self.rom.parent, ROMS / 'n64'):
            if not directory.is_dir():
                continue

            files = {file.name.lower(): file for file in directory.iterdir() if file.is_file()}
            for cartridge in names:
                if cartridge in files:
                    return files[cartridge]

        return None

    def _install_ipl(self) -> None:
        # The other cores read the same file from another place
        ipl = BIOS / 'Mupen64plus' / 'IPL.n64'
        source = BIOS / '64DD_IPL.bin'

        if ipl.exists():
            return

        if not source.exists():
            _logger.warning('No 64DD IPL found, neither %s nor %s', ipl, source)
            return

        ipl.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, ipl)

    @cached_property
    def rom_argument(self) -> str | Path | None:
        # A disk is given with its cartridge in get_command_arguments()
        return None if self._is_disk else self.rom

    def get_command_arguments(self) -> list[str | Path] | None:
        if self._is_disk or self.system == 'n64dd':
            self._install_ipl()

        if not self._is_disk:
            return None

        cartridge = self._disk_cartridge
        if cartridge is None:
            cartridge = _BLANK_CARTRIDGE
            _write_blank_cartridge(cartridge)

        _logger.info('Starting the disk with the cartridge %s', cartridge)

        return [self.rom, '--subsystem', 'ndd', cartridge]

    def force_gfx_backend(self, default_gfx_backend: str, /) -> str | None:
        # the core switches RetroArch to vulkan for this plugin
        if self.config.get('mupen64plus-rdpPlugin') == 'parallel':
            return 'vulkan'

        return super().force_gfx_backend(default_gfx_backend)

    def set_core_options(self, core_options: LibretroConfig, /) -> None:
        # Threaded Rendering
        core_options.set('mupen64plus-ThreadedRenderer', 'True')

        # Use High-Res Textures Pack
        # .htc files must be placed in 'Mupen64plus/cache'
        core_options.set('mupen64plus-txHiresEnable', 'True')

        # Video 4:3 Resolution
        core_options.set_from_config('mupen64plus-43screensize', default='320x240')

        # Video 16:9 Resolution
        core_options.set_from_config('mupen64plus-169screensize', default='640x360')

        # Widescreen Hack
        # Increases from 4:3 to 16:9 in 3D games (bad for 2D)
        if (
            self.config.get('mupen64plus-aspect') == '16:9 adjusted'
            and self.config.get('ratio') == '16/9'
            and self.config.get('bezel') == 'none'
        ):
            aspect = '16:9 adjusted'
        else:
            aspect = '4:3'

        core_options.set('mupen64plus-aspect', aspect)

        # Bilinear Filtering
        core_options.set_from_config('mupen64plus-BilinearMode', default='standard')

        # Anti-aliasing (MSA)
        core_options.set_from_config('mupen64plus-MultiSampling', default='0')

        # Texture Filtering
        core_options.set_from_config('mupen64plus-txFilterMode', default='None')

        # Texture Enhancement
        core_options.set_from_config('mupen64plus-txEnhancementMode', default='None')

        # Controller rumble settings
        for pak_number in range(1, 5):
            pak_default = 'memory' if pak_number == 1 else 'none'
            pak_key = f'mupen64plus-pak{pak_number}'
            pak_value = self.config.get(pak_key, pak_default)

            if pak_value == 'auto_rumble':
                pak_value = 'rumble' if self.metadata.get('controller_rumble') == 'true' else pak_default

            core_options.set(pak_key, pak_value)

        # RDP Plugin
        core_options.set_from_config('mupen64plus-rdp-plugin', 'mupen64plus-rdpPlugin', default='gliden64')

        # RSP Plugin
        core_options.set_from_config('mupen64plus-rsp-plugin', 'mupen64plus-rspPlugin', default='hle')

        # CPU Core
        core_options.set_from_config('mupen64plus-cpucore', 'mupen64plus-cpuCore', default='dynamic_recompiler')

        # Framerate
        core_options.set_from_config('mupen64plus-Framerate', default='Original')

        # Parallel-RDP Upscaling
        core_options.set_from_config('mupen64plus-parallel-rdp-upscaling', default='1x')

        # Joystick deadzone
        core_options.set_from_config(
            'mupen64plus-astick-deadzone',
            'mupen64plus-deadzone',
            default='0' if self.config.use_wheels and self.wheels else '15',
        )

        # Joystick sensitivity
        core_options.set_from_config('mupen64plus-astick-sensitivity', 'mupen64plus-sensitivity', default='100')
