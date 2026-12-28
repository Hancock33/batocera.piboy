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

import json
import logging
import shutil
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass
from batocera_launch import (
    BezelFiles,
    add_tattoo_image,
    create_gun_border_image,
    create_transparent_image,
    get_image_size,
)
from batocera_launch_mame_common import get_machine_rotation

from .base import MAMEBase

_logger: Final = logging.getLogger(__name__)


@cached_dataclass
class MAMEBezels(MAMEBase):
    async def prepare_bezel(self) -> Path | None:
        try:
            await self.__write_bezel_config(self.bezel_set)
        except Exception:
            _logger.exception('Bezel setup failed, continuing without it')
            await self.__write_bezel_config(None)

    async def __write_bezel_config(self, bezel_set: str | None, /) -> None:
        # MAME looks for the artwork of the machine it runs: the model of a MESS system, or the rom
        if self.mess_system_info is not None and self.mess_system_info.name:
            machine = self.config.get_str('altmodel') or self.mess_system_info.name
        else:
            machine = self.rom.stem

        artwork_dir = Path('/var/run/mame_artwork')
        tmp_zip_dir = artwork_dir / machine

        # clean, in case no bezel is set, and in case we want to recreate it
        # MAME also uses the artwork of the parent machine, so remove what other launches left too
        if artwork_dir.exists():
            shutil.rmtree(artwork_dir)

        gun_border_dimensions = self.gun_border_dimensions

        if bezel_set is None and gun_border_dimensions is None:
            return

        if (float(self.resolution.width) / float(self.resolution.height) < 1.6) and gun_border_dimensions is None:
            return

        # let's generate the zip file
        tmp_zip_dir.mkdir(parents=True)

        # bezel info
        if bezel_set is None:
            if gun_border_dimensions is not None:
                bezel_files = None
            else:
                return
        else:
            bezel_files = self.bezel_files
            if bezel_files is None and gun_border_dimensions is None:
                return

        # create an empty bezel
        if bezel_files is None:
            overlay_png_file = Path('/tmp/bezel_transmame_black.png')
            create_transparent_image(overlay_png_file, self.resolution.width, self.resolution.height)
            bezel_files = BezelFiles(overlay_png_file)

        # copy the png inside
        if bezel_files.mame_zip is not None and bezel_files.mame_zip.exists():
            (artwork_dir / f'{machine}.zip').symlink_to(bezel_files.mame_zip)

            # hum, not nice if guns need borders
            return

        if bezel_files.layout is not None and bezel_files.layout.exists():
            (tmp_zip_dir / 'default.lay').symlink_to(bezel_files.layout)
            png_file = tmp_zip_dir / bezel_files.png.name
            png_file.symlink_to(bezel_files.png)
        else:
            png_file = tmp_zip_dir / 'default.png'
            png_file.symlink_to(bezel_files.png)

            if bezel_files.info is not None and bezel_files.info.exists():
                bz_info_data = json.loads(bezel_files.info.read_text())

                image_width: int = bz_info_data['width']
                image_height: int = bz_info_data['height']
                bz_y: int = bz_info_data['top']
                bz_x: int = bz_info_data['left']
                bz_bottom: int = bz_info_data['bottom']
                bz_right: int = bz_info_data['right']
                bz_alpha: float = bz_info_data.get('opacity', 1.0)  # Just in case it's not set in the info file

                bz_width = image_width - bz_x - bz_right
                bz_height = image_height - bz_y - bz_bottom
            else:
                image_width, image_height = get_image_size(bezel_files.png)
                rotate = await get_machine_rotation(machine)

                # assumes that all bezels are set up for 4:3H or 3:4V aspects
                if rotate == 270 or rotate == 90:
                    bz_width = int(image_height * (3 / 4))
                else:
                    bz_width = int(image_height * (4 / 3))
                bz_height = image_height
                bz_x = int((image_width - bz_width) / 2)
                bz_y = 0
                bz_alpha = 1.0

            (tmp_zip_dir / 'default.lay').write_text(f'''<mamelayout version="2">
    <element name="bezel"><image file="default.png" /></element>
    <view name="bezel">
        <screen index="0"><bounds x="{bz_x}" y="{bz_y}" width="{bz_width}" height="{bz_height}" /></screen>
        <element ref="bezel"><bounds x="0" y="0" width="{image_width}" height="{image_height}" alpha="{bz_alpha}" /></element>
    </view>
</mamelayout>
''')
        if self.config.get_str('bezel.tattoo', '0') != '0':
            output_png_file = Path('/tmp/bezel_tattooed.png')

            try:
                add_tattoo_image(png_file, output_png_file, self.config)
            except Exception:
                _logger.exception('Tattoo failed, continuing without it')
            else:
                png_file.unlink(missing_ok=True)
                png_file.symlink_to(output_png_file)

        # borders for guns
        if gun_border_dimensions is not None:
            output_png_file = Path('/tmp/bezel_gunborders.png')
            create_gun_border_image(
                png_file,
                output_png_file,
                gun_border_dimensions,
                self.guns_border_ratio,
                inner_color=self.gun_borders_color,
            )

            try:
                png_file.unlink()
            except Exception:
                pass

            png_file.symlink_to(output_png_file)
