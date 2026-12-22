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
from typing import TYPE_CHECKING

import pytest
from batocera_launch_flycast import emulator
from batocera_launch_flycast.emulator import Flycast

from batocera_common.configparser import CaseSensitiveConfigParser
from batocera_common.paths import BIOS, CONFIGS, SAVES
from batocera_launch.devices.controller import Controller
from batocera_launch.types import Resolution

if TYPE_CHECKING:
    from pyfakefs.fake_filesystem import FakeFilesystem
    from pytest_mock import MockerFixture

    from batocera_launch import Command, SystemConfig
    from batocera_launch.rom import Rom

pytestmark = [pytest.mark.launch_config_emulator('flycast'), pytest.mark.launch_config_system('dreamcast')]

_CONFIG_PATH = CONFIGS / 'flycast' / 'emu.cfg'


@pytest.fixture(autouse=True)
def files(fake_fs: FakeFilesystem, mocker: MockerFixture) -> None:
    blank = Path('/blank.bin')
    blank.write_bytes(b'vmu')
    mocker.patch.object(emulator, 'VMU_BLANK', blank)
    mocker.patch.object(emulator, 'state_manager', return_value=mocker.Mock(slot=None, boot_in_slot=False))


@pytest.fixture
def flycast(mocker: MockerFixture, launch_config: SystemConfig, launch_rom: Rom) -> Flycast:
    flycast = Flycast(config=launch_config, profiler=mocker.Mock())
    flycast.rom = launch_rom
    flycast.guns = []
    flycast.controllers = []
    flycast.resolution = Resolution(1920, 1080)
    return flycast


def _controller(player_number: int, index: int, /) -> Controller:
    return Controller(
        name='Pad',
        type='joystick',
        guid='guid',
        player_number=player_number,
        index=index,
        real_name='Pad',
        device_path=f'/dev/input/event{index}',
        button_count=10,
        hat_count=1,
        axis_count=6,
        inputs_={},
    )


async def _configure(flycast: Flycast, /) -> tuple[Command, CaseSensitiveConfigParser]:
    command = await flycast.configure()
    config = CaseSensitiveConfigParser(interpolation=None)
    config.read(_CONFIG_PATH)
    return command, config


async def test_defaults(flycast: Flycast) -> None:
    command, config = await _configure(flycast)

    assert command.args == ['/usr/bin/flycast', flycast.rom]
    assert command.env['FLYCAST_DATADIR'] == SAVES / 'dreamcast'
    assert command.env['FLYCAST_BIOS_PATH'] == BIOS / 'dc'
    assert dict(config['window']) == {'fullscreen': 'yes', 'width': '1920', 'height': '1080'}
    assert config['config']['rend.Resolution'] == '480'
    assert config['config']['Dreamcast.AutoLoadState'] == 'no'
    assert config['achievements']['Enabled'] == 'no'


@pytest.mark.parametrize(
    ('content', 'warned'), [('[config]\nrend.Fog = yes\n', False), ('\0\0\0\0', True)], ids=['good', 'damaged']
)
async def test_damaged_config_is_logged(
    caplog: pytest.LogCaptureFixture, flycast: Flycast, content: str, warned: bool
) -> None:
    _CONFIG_PATH.parent.mkdir(parents=True)
    _CONFIG_PATH.write_text(content)

    _, config = await _configure(flycast)

    assert ('Could not read all of' in caplog.text) is warned
    assert config['window']['fullscreen'] == 'yes'


async def test_vmus_are_created_once(flycast: Flycast) -> None:
    flycast.saves_dir.mkdir(parents=True)
    flycast.vmua1_path.write_bytes(b'saved game')

    await _configure(flycast)

    assert flycast.vmua1_path.read_bytes() == b'saved game'
    assert flycast.vmua2_path.read_bytes() == b'vmu'


@pytest.mark.parametrize(
    ('launch_config_user_settings', 'renderer', 'per_strip'),
    [
        ({}, '4', 'no'),
        ({'flycast_sorting': '2'}, '4', 'yes'),
        ({'flycast_sorting': '3'}, '5', 'no'),
        ({'flycast_renderer': '0'}, '0', 'no'),
        ({'flycast_renderer': '0', 'flycast_sorting': '3'}, '3', 'no'),
        ({'flycast_renderer': '4'}, '4', 'no'),
        ({'flycast_renderer': '4', 'flycast_sorting': '3'}, '5', 'no'),
    ],
)
async def test_renderer(flycast: Flycast, renderer: str, per_strip: str) -> None:
    _, config = await _configure(flycast)

    assert config['config']['pvr.rend'] == renderer
    assert config['config']['rend.PerStripSorting'] == per_strip


async def test_controllers_are_on_their_players_port(flycast: Flycast) -> None:
    flycast.controllers = [_controller(1, 3), _controller(2, 0)]

    _, config = await _configure(flycast)

    assert config['input']['maple_sdl_joystick_3'] == '0'
    assert config['input']['maple_sdl_joystick_0'] == '1'
    assert config['input']['device2'] == '0'


@pytest.mark.launch_config_user_settings({'use_guns': '1'})
async def test_guns_take_the_first_ports(mocker: MockerFixture, flycast: Flycast) -> None:
    flycast.guns = [mocker.Mock(node='/dev/input/event9')]
    flycast.controllers = [_controller(1, 0), _controller(2, 1)]

    command, config = await _configure(flycast)

    assert config['input']['device1'] == '7'
    assert not config.has_option('input', 'maple_sdl_joystick_0')
    assert config['input']['device2'] == '0'
    assert command.env['LIGHTGUN1'] == '/dev/input/event9'


async def test_save_state_slot(mocker: MockerFixture, flycast: Flycast) -> None:
    mocker.patch.object(emulator, 'state_manager', return_value=mocker.Mock(slot=3, boot_in_slot=True))

    _, config = await _configure(flycast)

    assert config['config']['Dreamcast.SavestateSlot'] == '3'
    assert config['config']['Dreamcast.AutoLoadState'] == 'yes'


@pytest.mark.launch_config_user_settings({'flycast.config.rend.Fog': 'no', 'flycast.new.Option': '1'})
async def test_custom_options_and_existing_settings(flycast: Flycast) -> None:
    _CONFIG_PATH.parent.mkdir(parents=True)
    _CONFIG_PATH.write_text('[config]\nrend.Fog = yes\nUserSetting = kept\n')

    _, config = await _configure(flycast)

    assert config['config']['rend.Fog'] == 'no'
    assert config['config']['UserSetting'] == 'kept'
    assert config['new']['Option'] == '1'
