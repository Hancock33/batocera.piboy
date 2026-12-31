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
from typing import TYPE_CHECKING, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

if TYPE_CHECKING:
    from pathlib import Path

_logger = logging.getLogger(__name__)

_TERRAIN_DETAIL: Final[dict[str, tuple[str, str]]] = {
    '0': ('3', '10'),
    '1': ('4', '9'),
    '2': ('5', '7'),
}

_MODEL_DETAIL: Final[dict[str, tuple[str, str, str]]] = {
    '0': ('0.25', '0.25', '0.25'),
    '1': ('0.25', '0.35', '0.35'),
    '2': ('0.45', '0.35', '0.45'),
    '3': ('0.55', '0.5', '0.55'),
    '4': ('0.9', '0.9', '0.9'),
    '5': ('1.0', '1.0', '1.0'),
}

_EFFECTS_DETAIL: Final[dict[str, tuple[str, str]]] = {
    '1': ('0.3', '23'),
    '2': ('0.5', '22'),
    '3': ('0.7', '20'),
    '4': ('0.8', '18'),
    '5': ('0.95', '15'),
    '6': ('1.0', '10'),
}

_CURVE_DETAIL: Final[dict[str, str]] = {
    '0': '20',
    '1': '10',
    '3': '3',
}


# The start button always opens the menu
_PAD_BINDS: Final[dict[str, str]] = {
    'bind PAD0_LEFTSTICK_UP': '+forward',
    'bind PAD0_LEFTSTICK_DOWN': '+back',
    'bind PAD0_LEFTSTICK_LEFT': '+moveleft',
    'bind PAD0_LEFTSTICK_RIGHT': '+moveright',
    'bind PAD0_RIGHTSTICK_UP': '+lookup',
    'bind PAD0_RIGHTSTICK_DOWN': '+lookdown',
    'bind PAD0_RIGHTSTICK_LEFT': '+left',
    'bind PAD0_RIGHTSTICK_RIGHT': '+right',
    'bind PAD0_LEFTTRIGGER': '+attacksecondary',
    'bind PAD0_RIGHTTRIGGER': '+attackprimary',
    'bind PAD0_LEFTSHOULDER': '+leanleft',
    'bind PAD0_RIGHTSHOULDER': '+leanright',
    'bind PAD0_A': '+use',
    'bind PAD0_B': '+moveup',
    'bind PAD0_X': 'reload',
    'bind PAD0_Y': 'weapdrop',
    'bind PAD0_LEFTSTICK_CLICK': '+scores',
    'bind PAD0_RIGHTSTICK_CLICK': 'toggleitem',
    'bind PAD0_DPAD_UP': '+speed',
    'bind PAD0_DPAD_DOWN': '+movedown',
    'bind PAD0_DPAD_LEFT': 'weapprev',
    'bind PAD0_DPAD_RIGHT': 'weapnext',
}


def _add_missing_options(file_path: Path, options: dict[str, str], /) -> None:
    # unlike the other options these can be changed in the game
    # the game does not write UTF-8, so keep any other bytes as they are
    content = file_path.read_text(errors='surrogateescape')
    keys = {' '.join(line.split()[:2]).lower() for line in content.splitlines()}
    missing = [f'{key} "{value}"\n' for key, value in options.items() if key.lower() not in keys]
    if missing:
        if content and not content.endswith('\n'):
            content += '\n'
        file_path.write_text(content + ''.join(missing), errors='surrogateescape')


def _update_config_file(file_path: Path, options_to_set: dict[str, str], /) -> None:
    if file_path.is_file():
        lines = file_path.read_text(errors='surrogateescape').splitlines(keepends=True)
        options_in_file: set[str] = set()
        for i, line in enumerate(lines):
            stripped_line = line.strip()
            for key, value in options_to_set.items():
                if stripped_line.startswith(f'{key} '):
                    lines[i] = f'{key} "{value}"\n'
                    options_in_file.add(key)
                    break
        lines.extend(f'{key} "{value}"\n' for key, value in options_to_set.items() if key not in options_in_file)
        file_path.write_text(''.join(lines), errors='surrogateescape')
    else:
        file_path.write_text(''.join(f'{key} "{value}"\n' for key, value in options_to_set.items()))


@cached_dataclass
class OpenMOHAA(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'openmohaa',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'save_state': 'KEY_F5',
                'restore_state': 'KEY_F9',
                'menu': 'KEY_ESC',
                'pause': 'KEY_PAUSE',
            },
        }

    @property
    def needs_mouse(self) -> bool:
        return True

    @cached_property
    def in_game_ratio(self) -> float:
        return 16 / 9

    @property
    def execution_path(self) -> Path | None:
        return self.rom.parent

    async def configure(self) -> Command:
        rom_name = self.rom.name.lower()
        variant_subdir = 'main'
        target_game = '0'
        if 'spear' in rom_name:
            _logger.info('Found Spearhead!')
            variant_subdir = 'mainta'
            target_game = '1'
        elif 'break' in rom_name:
            _logger.info('Found Breakthrough!')
            variant_subdir = 'maintt'
            target_game = '2'

        config_file = self.config_dir / variant_subdir / 'configs' / 'omconfig.cfg'
        config_file.parent.mkdir(parents=True, exist_ok=True)

        ter_maxlod, ter_error = _TERRAIN_DETAIL.get(self.config.get_str('mohaa_terrain', ''), ('6', '4'))
        r_lodviewmodelcap, r_lodcap, r_lodscale = _MODEL_DETAIL.get(
            self.config.get_str('mohaa_model', ''),
            ('0.25', '0.35', '5'),
        )
        cg_effectdetail, vss_maxcount = _EFFECTS_DETAIL.get(
            self.config.get_str('mohaa_effects', ''),
            ('0.2', '22'),
        )

        options_to_set = {
            'seta r_mode': '-1',
            'seta r_fullscreen': '1',
            'seta r_allowResize': '0',
            'seta r_centerWindow': '1',
            'seta r_customheight': str(self.resolution.height),
            'seta r_customwidth': str(self.resolution.width),
            'seta r_customaspect': '1',
            'seta in_joystick': '1',
            'seta in_joystickUseAnalog': '1',
            'bind [': 'weapprev',
            'bind ]': 'weapnext',
            # -= Video Options =-
            'seta r_colorbits': self.config.get_str('mohaa_colour', '0'),
            'seta r_picmip': self.config.get_str('mohaa_texture', '1'),
            'seta r_texturebits': self.config.get_str('mohaa_texture_colour', '0'),
            'seta r_textureMode': self.config.get_str('mohaa_texture_filter', 'GL_LINEAR_MIPMAP_NEAREST'),
            'seta cg_marks_add': self.config.get_str('mohaa_decals', '0'),
            'seta cg_rain': self.config.get_str('mohaa_weather', '0'),
            'seta r_gamma': self.config.get_str('mohaa_brightness', '1.000000'),
            'seta r_ext_compressed_textures': self.config.get_str('mohaa_compression', '0'),
            # -= Advanced Options =-
            'seta cg_drawviewmodel': self.config.get_str('mohaa_view', '2'),
            'seta cg_shadows': self.config.get_str('mohaa_shadows', '1'),
            'seta ter_maxlod': ter_maxlod,
            'seta ter_error': ter_error,
            'seta r_lodviewmodelcap': r_lodviewmodelcap,
            'seta r_lodcap': r_lodcap,
            'seta r_lodscale': r_lodscale,
            'seta cg_effectdetail': cg_effectdetail,
            'seta vss_maxcount': vss_maxcount,
            'seta r_subdivisions': _CURVE_DETAIL.get(self.config.get_str('mohaa_curve', ''), '4'),
            'seta g_subtitle': self.config.get_str('mohaa_subtitles', '0'),
            'seta r_fastdlights': self.config.get_str('mohaa_dynamic_lighting', '1'),
            'seta r_fastentlight': self.config.get_str('mohaa_entity_lighting', '1'),
            'seta vss_draw': self.config.get_str('mohaa_smoke', '0'),
            'seta ui_weaponsbar': self.config.get_str('mohaa_weapons', '1'),
            'seta ui_crosshair': self.config.get_str('mohaa_crosshair', '1'),
        }

        _update_config_file(config_file, options_to_set)
        _add_missing_options(config_file, _PAD_BINDS)

        return Command(
            [
                '/usr/bin/openmohaa/openmohaa',
                '+set',
                'com_homepath',
                # Not the full config_path
                'configs/openmohaa',
                # Set the target game via command line argument
                '+set',
                'com_target_game',
                target_game,
            ]
        )
