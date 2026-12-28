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
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

# Game modules, which the game only looks for in its data and home folders
_MODULES_SRC: Final = Path('/usr/bin/rtcw/main')
# main in the DEFAULT_BASEDIR of iortcw.mk
_MODULES_DST: Final = ROMS / 'ports' / 'rtcw' / 'main'

# Controls and the settings that differ from the game's own defaults
_DEFAULT_CONFIG: Final[str] = r"""
unbindall
bind TAB "+scores"
bind ENTER "+activate"
bind ESCAPE "togglemenu"
bind SPACE "+moveup"
bind ' "+useitem"
bind , "itemprev"
bind - "zoomout"
bind . "itemnext"
bind 0 "weaponbank 10"
bind 1 "weaponbank 1"
bind 2 "weaponbank 2"
bind 3 "weaponbank 3"
bind 4 "weaponbank 4"
bind 5 "weaponbank 5"
bind 6 "weaponbank 6"
bind 7 "weaponbank 7"
bind 8 "weaponbank 8"
bind 9 "weaponbank 9"
bind = "zoomin"
bind [ "weapnext"
bind \ "+mlook"
bind ] "weapprev"
bind ` "toggleconsole"
bind a "+moveleft"
bind b "+zoom"
bind c "+movedown"
bind d "+moveright"
bind e "+leanright"
bind f "+activate"
bind g "+kick"
bind n "notebook"
bind q "+leanleft"
bind r "+reload"
bind s "+back"
bind w "+forward"
bind x "+kick"
bind z "weapalt"
bind ~ "toggleconsole"
bind CAPSLOCK "+speed"
bind PAUSE "pause"
bind UPARROW "+forward"
bind DOWNARROW "+back"
bind LEFTARROW "+left"
bind RIGHTARROW "+right"
bind ALT "+strafe"
bind CTRL "+attack"
bind SHIFT "+sprint"
bind DEL "+lookdown"
bind PGDN "+lookup"
bind END "centerview"
bind F4 "+scores"
bind F5 "savegame quicksave"
bind F9 "loadgame quicksave"
bind F11 "screenshot"
bind MOUSE1 "+attack"
bind MOUSE2 "+moveup"
bind MOUSE3 "weapalt"
bind MWHEELDOWN "weapnext"
bind MWHEELUP "weapprev"
bind PAD0_A "+moveup"
bind PAD0_X "+movedown"
bind PAD0_Y "+useitem"
bind PAD0_B "+activate"
bind PAD0_LEFTSHOULDER "weapnext"
bind PAD0_RIGHTSHOULDER "weapprev"
bind PAD0_LEFTSTICK_LEFT "+moveleft"
bind PAD0_LEFTSTICK_RIGHT "+moveright"
bind PAD0_LEFTSTICK_UP "+forward"
bind PAD0_LEFTSTICK_DOWN "+back"
bind PAD0_RIGHTSTICK_LEFT "+left"
bind PAD0_RIGHTSTICK_RIGHT "+right"
bind PAD0_RIGHTSTICK_UP "+lookup"
bind PAD0_RIGHTSTICK_DOWN "+lookdown"
bind PAD0_LEFTTRIGGER "+speed"
bind PAD0_RIGHTTRIGGER "+attack"
seta com_recommendedSet "1"
seta r_texturebits "32"
seta r_colorbits "32"
seta r_depthbits "24"
seta r_dynamiclight "0"
seta r_textureMode "GL_LINEAR_MIPMAP_NEAREST"
seta s_musicvolume "0.8"
seta cg_brassTime "2500"
seta ui_WolfFirstRun "1"
seta g_gameskill "1"
seta r_primitives "0"
""".lstrip()


@cached_dataclass
class IORTCW(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'rtcw',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'menu': 'KEY_ESC',
                'pause': 'KEY_ESC',
                'save_state': 'KEY_F5',
                'restore_state': 'KEY_F9',
            },
        }

    @cached_property
    def in_game_ratio(self) -> float:
        return 16 / 9

    @cached_property
    def config_file(self) -> Path:
        # the game saves its config in its home folder, and prefers it to the one in rtcw/main
        return self.rom.parent / 'rtcw' / 'main' / 'wolfconfig.cfg'

    async def configure(self) -> Command:
        # every time, so that they always match the installed game
        shutil.copytree(_MODULES_SRC, _MODULES_DST, dirs_exist_ok=True)

        self.config_file.parent.mkdir(parents=True, exist_ok=True)

        filtering = self.config.get_str('iortcw_filtering', '0')
        aa = self.config.get_str('iortcw_aa', '0')

        options_to_set = {
            'seta r_mode': '-1',
            'seta r_noborder': '1',
            'seta r_fullscreen': '1',
            'seta r_allowResize': '0',
            'seta r_centerWindow': '1',
            'seta r_inGameVideo': '1',
            'seta r_customheight': str(self.resolution.height),
            'seta r_customwidth': str(self.resolution.width),
            'seta in_joystick': '1',
            'seta in_joystickUseAnalog': '1',
            'seta cl_renderer': self.config.get_str('iortcw_api', 'opengl1'),
            'seta r_swapInterval': self.config.get_bool('iortcw_vsync', return_values=('1', '0')),
            'seta com_maxfps': self.config.get_str('iortcw_fps', '60'),
            'seta r_ext_texture_filter_anisotropic': '0' if filtering == '0' else '1',
            'seta r_ext_max_anisotropy': '2' if filtering == '0' else filtering,
            'seta r_ext_multisample': aa,
            'seta r_ext_framebuffer_multisample': aa,
            'seta com_introplayed': self.config.get_bool('iortcw_skip_video', return_values=('1', '0')),
            'seta cl_language': self.config.get_str('iortcw_language', '0'),
        }

        self._update_config_file(options_to_set)

        # the game's home folder is XDG_DATA_HOME + /rtcw
        return Command(
            ['/usr/bin/rtcw/iowolfsp'],
            env={'XDG_DATA_HOME': self.rom.parent},
        )

    def _update_config_file(self, options_to_set: dict[str, str], /) -> None:
        # the game does not write UTF-8, so keep any other bytes as they are
        if self.config_file.is_file():
            config = self.config_file.read_text(encoding='utf-8', errors='surrogateescape')
        else:
            config = _DEFAULT_CONFIG

        lines = config.splitlines(keepends=True)

        for key, value in options_to_set.items():
            option_line = f'{key} "{value}"\n'
            if any(line.startswith(f'{key} ') for line in lines):
                lines = [option_line if line.startswith(f'{key} ') else line for line in lines]
            else:
                lines.append(option_line)

        self.config_file.write_text(''.join(lines), encoding='utf-8', errors='surrogateescape')
