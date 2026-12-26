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

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass
from batocera_common.paths import BIOS, CONFIGS, SAVES, SCREENSHOTS
from batocera_launch import Command, state_manager
from batocera_launch.devices.gun import Gun
from batocera_launch.paths import USER_DECORATIONS
from batocera_launch_mame_common import (
    SOFT_LIST_DIR,
    MessSystemInfo,
    get_autorun_command,
    get_blank_disk_args,
    get_mess_control_type,
    get_mess_media_args,
    get_mess_system_args,
    get_soft_list,
    is_subdir_soft_list,
    precalibrate_mame_guns,
    set_up_coin_limit,
    set_up_soft_list,
)
from batocera_launch_mame_common.paths import MAME_BIN_DIR

from .base import MAMEBase
from .bezels import MAMEBezels
from .controllers import MAMEControllers

_HASH_DIR: Final = SOFT_LIST_DIR / 'hash'


@cached_dataclass
class MAME(MAMEControllers, MAMEBezels, MAMEBase):
    def precalibrate_guns(self) -> None:
        if self.system != 'mame':
            return

        precalibrate_mame_guns(self.rom, self.gun_precalibration_dir, self.saves_dir)

    async def configure(self) -> Command:
        for path in [
            self.config_dir,
            self.saves_dir / 'nvram',
            self.saves_dir / 'cfg',
            self.saves_dir / 'input',
            self.saves_dir / 'state',
            self.saves_dir / 'diff',
            self.saves_dir / 'comments',
            self.bios_dir / 'artwork' / 'crosshairs',
            self.cheats_dir,
            self.saves_dir / 'plugins',
            self.config_dir / 'ctrlr',
            self.config_dir / 'ini',
        ]:
            path.mkdir(parents=True, exist_ok=True)

        mess_system = self.mess_system_info
        mess_model = '' if mess_system is None else mess_system.name

        soft_list = get_soft_list(self.config, self.system, self.rom) if mess_system is not None else ''

        args: list[str | Path] = [MAME_BIN_DIR / 'mame', '-sound', 'sdl', '-skip_gameinfo']

        if mess_system is None:
            args.extend(['-rompath', f'{self.rom.parent};{self.bios_dir};{BIOS}'])
        else:
            if is_subdir_soft_list(soft_list):
                args.extend(['-rompath', f'{self.rom.parent};{self.bios_dir};{BIOS};{self.roms_dir};{SOFT_LIST_DIR}'])
            else:
                args.extend(['-rompath', f'{self.rom.parent};{self.bios_dir};{BIOS};{self.roms_dir}'])

        # Various paths
        args.extend(
            [
                '-bgfx_path',
                MAME_BIN_DIR / 'bgfx',
                '-fontpath',
                MAME_BIN_DIR,
                '-languagepath',
                MAME_BIN_DIR / 'language',
                '-pluginspath',
                f'{MAME_BIN_DIR / "plugins"};{self.saves_dir / "plugins"}',
                '-samplepath',
                self.bios_dir / 'samples',
                '-artpath',
                f'/var/run/mame_artwork/;{MAME_BIN_DIR / "artwork"};{self.bios_dir / "artwork"};{USER_DECORATIONS}',
                # Enable cheats
                '-cheat',
                '-cheatpath',
                self.cheats_dir,
                # MAME saves a lot of stuff, we need to map this on /userdata/saves/mame/<subfolder> for each one
                '-nvram_directory',
                self.saves_dir / 'nvram',
            ]
        )

        # -verbose also enables debug pop-up messages during gameplay
        if self.es_settings.get_str('LogLevel') == 'debug':
            args.extend(['-verbose', '-oslog'])

        # Set custom config path if option is selected or default path if not
        custom_cfg = self.config.get_bool('customcfg')

        config_path = (self.config_dir / mess_system.name) if mess_system is not None else self.config_dir
        config_path = (config_path / 'custom') if custom_cfg else config_path

        config_path.mkdir(parents=True, exist_ok=True)

        # MAME will create custom configs per game for MAME ROMs and MESS ROMs with no system attached (LCD games, TV games, etc.)
        # This will allow an alternate config path per game for MESS console/computer ROMs that may need additional config.
        if self.config.get_bool('pergamecfg') and mess_system is not None and mess_system.name:
            config_path = self.config_dir / mess_system.name / self.rom.name
            config_path.mkdir(parents=True, exist_ok=True)

        args.extend(
            [
                '-cfg_directory',
                config_path,
                '-input_directory',
                self.saves_dir / 'input',
                '-state_directory',
                state_manager(self.config).es_dir or self.saves_dir / 'state',
                *self.state_args,
                '-snapshot_directory',
                SCREENSHOTS,
                '-diff_directory',
                self.saves_dir / 'diff',
                '-comment_directory',
                self.saves_dir / 'comments',
                '-homepath',
                self.saves_dir / 'plugins',
                '-ctrlrpath',
                self.config_dir / 'ctrlr',
                '-inipath',
                f'{self.config_dir};{self.config_dir / "ini"}',
                '-crosshairpath',
                self.bios_dir / 'artwork' / 'crosshairs',
                '-joystickprovider',
                'sdljoy',
                '-mouseprovider',
                'udev',
            ]
        )

        if soft_list:
            args.extend(
                [
                    '-swpath',
                    SOFT_LIST_DIR,
                    '-hashpath',
                    _HASH_DIR,
                ]
            )

        # TODO These paths are not handled yet
        # TODO -swpath              path to loose software - might use if we want software list MESS support

        # BGFX video engine : https://docs.mamedev.org/advanced/bgfx.html
        video = self.config.get('video')
        if video == 'bgfx':
            # BGFX backend
            bgfxbackend = self.config.get('bgfxbackend', 'automatic')

            args.extend(
                [
                    '-video',
                    'bgfx',
                    '-bgfx_backend',
                    'auto' if bgfxbackend == 'automatic' else bgfxbackend,
                    # BGFX shader effects
                    '-bgfx_screen_chains',
                    self.config.get('bgfxshaders', 'default'),
                ]
            )
        # Other video modes
        elif video in ('accel', 'opengl'):
            args.extend(['-video', video])
        else:
            args.extend(['-video', 'auto'])

        # Refresh rate options to help with screen tearing
        # syncrefresh is unlisted, it requires specific display timings and 99.9% of users will get unplayable games.
        # Leaving it so it can be set manually, for CRT or other arcade-specific display users.
        if self.config.get_bool('vsync'):
            args.append('-waitvsync')
        if self.config.get_bool('syncrefresh'):
            args.append('-syncrefresh')

        # Draw the frame before throttling instead of after it
        if self.config.get_bool('lowlatency'):
            args.append('-lowlatency')

        # Skip frames to keep the game at full speed
        if self.config.get_bool('autoframeskip'):
            args.append('-autoframeskip')

        # Rotation / TATE options
        if (rotation := self.config.get('rotation')) in ['autoror', 'autorol']:
            args.append(f'-{rotation}')

        # Artwork crop
        if self.config.get_bool('artworkcrop'):
            args.append('-artwork_crop')

        # UI enable - for computer systems, the default sends all keys to the emulated system.
        # This will enable hotkeys, but some keys may pass through to MAME and not be usable in the emulated system.
        # Hotkey + D-Pad Up will toggle this when in use (scroll lock key)
        if self.config.get_bool('enableui', True):
            args.append('-ui_active')

        # Load selected plugins
        plugins_to_load: list[str] = []

        if self.config.get_bool('hiscoreplugin', True):
            plugins_to_load.append('hiscore')

        if self.config.get_bool('coindropplugin'):
            plugins_to_load.append('coindrop')

        if set_up_coin_limit(self.config, self.saves_dir / 'plugins'):
            plugins_to_load.append('coinlimit')

        if self.config.get_bool('dataplugin'):
            plugins_to_load.append('data')

        if self.config.get_bool('offscreenreload'):  # new offscreenreload for light gun games
            plugins_to_load.append('offscreenreload')

        if plugins_to_load:
            args.extend(['-plugins', '-plugin', ','.join(plugins_to_load)])

        use_mouse = self.use_mouse
        use_trackballs = self.use_trackballs
        use_spinners = self.use_spinners
        device_string = (
            'mouse'
            if use_mouse
            or (use_trackballs and len(self.trackballs) > 0)
            or (
                (use_spinners and len(self.spinners) > 0) or len(self.trackballs) > 0
            )  # we use trackballs instead of spinners if available
            else 'joystick'
        )

        args.extend(
            [
                '-dial_device',
                device_string,
                '-trackball_device',
                device_string,
                '-paddle_device',
                device_string,
                '-positional_device',
                device_string,
                '-mouse_device',
                device_string,
            ]
        )

        if use_mouse:
            args.append('-ui_mouse')

        multi_mouse = self.config.use_trackballs or self.config.use_spinners
        if multi_mouse:
            args.append('-multimouse')

        use_guns = self.config.use_guns
        if not use_guns:
            args.extend(
                [
                    '-lightgun_device',
                    device_string,
                    '-adstick_device',
                    device_string,
                ]
            )

        # guns
        if use_guns:
            args.extend(['-lightgunprovider', 'udev', '-lightgun_device', 'lightgun', '-adstick_device', 'lightgun'])

        # wheels
        if self.config.use_wheels and all(controller.device_path in self.wheels for controller in self.controllers):
            args.extend(['-joystick_deadzone', '0', '-joystick_saturation', '1'])

        if self.config.get_bool('multiscreens'):
            screens = await self.screens
            if len(screens) > 1:
                args.extend(['-numscreens', str(len(screens))])

        special_controller = 'none'

        # Finally we pass game name
        # MESS will use the full filename and pass the system & rom type parameters if needed.
        if not mess_system or not mess_system.name:
            args.append(self.rom.name)
        else:
            # Alternate system for machines that have different configs (i.e. computers with different hardware)
            if alt_model := self.config.get('altmodel'):
                mess_model = alt_model

            args.append(mess_model)

            system_args, special_controller = self.__get_system_args(mess_system, mess_model, soft_list)
            args.extend(system_args)

            autorun_command, autorun_delay = get_autorun_command(
                self.config_dir,
                self.system,
                self.rom,
                mess_system,
                self.config.get_str('altromtype'),
                soft_list,
            )
            if autorun_command:
                if autorun_command.startswith("'"):
                    autorun_command = autorun_command.replace("'", '')

                args.extend(['-autoboot_delay', str(autorun_delay), '-autoboot_command', autorun_command])

        self.write_control_config(config_path, mess_model, special_controller, custom_cfg)

        # If user provided a custom cmd file at the default location, use that as the customised commandArray
        if (default_custom_cmd_filepath := Path(f'{self.rom}.cmd')).is_file():
            args = default_custom_cmd_filepath.read_text().splitlines()  # pyright: ignore[reportAssignmentType]

        return Command(
            args,
            {
                'PWD': MAME_BIN_DIR,
                'XDG_CONFIG_HOME': CONFIGS,
                'XDG_CACHE_HOME': SAVES,
                **dict(Gun.get_envs_for_lightguns_sorting(self.guns)),
            },
        )

    def __get_system_args(
        self, mess_system: MessSystemInfo, mess_model: str, soft_list: str, /
    ) -> tuple[list[str | Path], str]:
        args: list[str | Path] = [
            *get_mess_system_args(self.config, self.system, self.rom, mess_model, soft_list, ti99_32kram=True)
        ]

        if soft_list:
            args.append(set_up_soft_list(soft_list, self.rom))

            _HASH_DIR.mkdir(parents=True, exist_ok=True)
            (_HASH_DIR / f'{soft_list}.xml').symlink_to(MAME_BIN_DIR / 'hash' / f'{soft_list}.xml')
        else:
            args.extend(get_mess_media_args(self.config, self.system, self.rom, mess_system, mess_model))

        args.extend(
            get_blank_disk_args(self.config, self.system, mess_model, self.saves_dir / self.system / self.rom.stem)
        )

        return args, get_mess_control_type(self.config, self.system, mess_model)
