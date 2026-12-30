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
from configparser import Error
from typing import TYPE_CHECKING, Final

from batocera_common.configparser import CaseSensitiveConfigParser
from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import CONFIGS
from batocera_launch import (
    Command,
    Emulator,
    HotkeysContext,
)

if TYPE_CHECKING:
    from pathlib import Path


_logger: Final = logging.getLogger(__name__)


def _split_autoexec(text: str, /) -> tuple[str, str]:
    """Separate the settings from the [autoexec] sections, which hold DOS commands and not key=value lines."""
    settings: list[str] = []
    autoexec: list[str] = []
    in_autoexec = False

    for line in text.splitlines(keepends=True):
        stripped = line.strip()
        if stripped.startswith('[') and stripped.endswith(']'):
            in_autoexec = stripped.lower() == '[autoexec]'
            if in_autoexec:
                continue
        (autoexec if in_autoexec else settings).append(line)

    return ''.join(settings), ''.join(autoexec)


@cached_dataclass
class DosBoxx(Emulator):
    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'dosboxx',
            'keys': {'exit': ['KEY_LEFTCTRL', 'KEY_F9']},
        }

    @cached_property
    def config_dir(self) -> Path:
        return CONFIGS / 'dosbox'

    async def configure(self) -> Command:
        game_conf_file = self.rom / 'dosbox.cfg'
        config_file = game_conf_file if game_conf_file.is_file() else (self.config_dir / 'dosboxx.conf')

        self.config_dir.mkdir(parents=True, exist_ok=True)

        ini_settings = CaseSensitiveConfigParser(interpolation=None)
        custom_config_file = self.config_dir / 'dosboxx-custom.conf'

        # Write to a custom config file to avoid overwriting by dosbox-x
        autoexec = ''
        if config_file.exists():
            settings, autoexec = _split_autoexec(config_file.read_text(errors='surrogateescape'))
            try:
                ini_settings.read_string(settings, source=str(config_file))
            except Error as e:
                # this file is never written back, so there is nothing to keep a copy of
                _logger.warning('Could not read %s, its settings are ignored: %s', config_file, e)
                ini_settings.clear()

        if not ini_settings.has_section('sdl'):
            ini_settings.add_section('sdl')
        ini_settings.set('sdl', 'output', 'opengl')

        # never ask for a working directory, there is nobody to answer the dialog
        if not ini_settings.has_section('dosbox'):
            ini_settings.add_section('dosbox')
        ini_settings.set('dosbox', 'working directory option', 'noprompt')
        # nor for a confirmation when the exit hotkey is used
        ini_settings.set('dosbox', 'quit warning', 'false')

        with custom_config_file.open('w', errors='surrogateescape') as config:
            ini_settings.write(config)
            if autoexec:
                config.write(f'[autoexec]\n{autoexec.rstrip()}\n')

        # -fullscreen removed as it crashes on N2
        args: list[str | Path] = ['/usr/bin/dosbox-x']

        autoexec_file = self.rom / 'dosbox.aut'
        if autoexec_file.exists():
            # Read dosbox.aut and append it to the custom config file
            with custom_config_file.open('a+') as f1:
                f1.write(autoexec_file.read_text())

            # Setting the defaultdir to the rom dir.
            # This way we can use relative paths to the rom directory
            # in dosbox.auto
            args.extend(['-exit', '-defaultdir', str(self.rom)])
        else:
            # Otherwise, mount the rom directory as c: and run dosbox.bat
            args.extend(['-c', f'mount c "{self.rom}"', '-c', 'c:'])
            has_bat = self.rom.is_dir() and any(file.name.lower() == 'dosbox.bat' for file in self.rom.iterdir())
            if has_bat:
                args.extend(['-c', 'dosbox.bat'])
            # Without anything to run, stay at the DOS prompt so that the game can be started by hand
            if has_bat or (autoexec and config_file == game_conf_file):
                args.append('-exit')

        args.extend(['-fastbioslogo', '-conf', str(custom_config_file)])

        return Command(args, env={'XDG_CONFIG_HOME': CONFIGS})
