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
from batocera_launch_pcsx2 import emulator
from batocera_launch_pcsx2.emulator import Pcsx2

from batocera_common.configparser import CaseSensitiveConfigParser
from batocera_common.paths import CONFIGS
from batocera_launch.devices.controller import Controller
from batocera_launch.devices.input import Input
from batocera_launch.paths import DATAINIT_DIR
from batocera_launch.types import Resolution

if TYPE_CHECKING:
    from pyfakefs.fake_filesystem import FakeFilesystem
    from pytest_mock import MockerFixture

    from batocera_launch import Command, SystemConfig
    from batocera_launch.rom import Rom

pytestmark = [pytest.mark.launch_config_emulator('pcsx2'), pytest.mark.launch_config_system('ps2')]

_INI_PATH = CONFIGS / 'PCSX2' / 'inis' / 'PCSX2.ini'
_DUALSHOCK_4 = '050000004c050000cc09000000810000'


@pytest.fixture(autouse=True)
def files(fake_fs: FakeFilesystem, mocker: MockerFixture) -> None:
    for path, content in (
        (Path('/proc/cpuinfo'), 'flags\t\t: fpu sse4_1 sse4_2\n'),
        (DATAINIT_DIR / 'bios' / 'ps2' / 'patches.zip', 'patches'),
    ):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
    mocker.patch.object(emulator, 'get_vulkan_info', return_value=None)
    mocker.patch.object(emulator, 'state_manager', return_value=mocker.Mock(boot_args=['-state', '1']))


@pytest.fixture
def pcsx2(mocker: MockerFixture, launch_config: SystemConfig, launch_rom: Rom) -> Pcsx2:
    pcsx2 = Pcsx2(config=launch_config, profiler=mocker.Mock())
    pcsx2.rom = launch_rom
    pcsx2.metadata = {}
    pcsx2.guns = []
    pcsx2.wheels = {}
    pcsx2.controllers = []
    pcsx2.resolution = Resolution(1920, 1080)
    return pcsx2


def _controller(index: int, /, *inputs: tuple[str, str, str, str], guid: str = 'guid') -> Controller:
    return Controller(
        name='Pad',
        type='joystick',
        guid=guid,
        player_number=index + 1,
        index=index,
        real_name='Pad',
        device_path=f'/dev/input/event{index}',
        button_count=10,
        hat_count=1,
        axis_count=6,
        inputs_=[(name, Input(name=name, type=kind, id=id, value=value)) for name, kind, id, value in inputs],
    )


async def _configure(pcsx2: Pcsx2, /) -> tuple[Command, CaseSensitiveConfigParser]:
    command = await pcsx2.configure()
    ini = CaseSensitiveConfigParser(interpolation=None)
    ini.read(_INI_PATH)
    return command, ini


async def test_defaults(pcsx2: Pcsx2) -> None:
    command, ini = await _configure(pcsx2)

    assert command.args == [emulator._PCSX2_BIN_DIR / 'pcsx2-qt', '-nogui', pcsx2.rom, '-state', '1']
    assert 'SDL_GAMECONTROLLERCONFIG' in command.env
    assert (pcsx2.bios_dir / 'patches.zip').read_text() == 'patches'
    assert ini['EmuCore/GS']['Renderer'] == '-1'
    assert ini['EmuCore/GS']['AspectRatio'] == 'Auto 4:3/3:2'
    assert ini['Achievements']['Enabled'] == 'false'
    assert ini['GameList']['RecursivePaths'] == str(pcsx2.roms_dir)


async def test_repeated_keys(pcsx2: Pcsx2) -> None:
    _INI_PATH.parent.mkdir(parents=True)
    _INI_PATH.write_text('[GameList]\nRecursivePaths = /a\nRecursivePaths = /b\n')

    _, ini = await _configure(pcsx2)

    assert ini['GameList']['RecursivePaths'] == str(pcsx2.roms_dir)


async def test_existing_files(pcsx2: Pcsx2) -> None:
    _INI_PATH.parent.mkdir(parents=True)
    _INI_PATH.write_text(
        '[UI]\nMainWindowGeometry = old\nTheme = kept\n'
        '[USB1]\nType = guncon2\nguncon2_C = Keyboard/C\n'
        '[Pad5]\nType = DualShock2\n'
    )
    (_INI_PATH.parent / 'GS.ini').touch()
    pcsx2.bios_dir.mkdir(parents=True)
    (pcsx2.bios_dir / 'patches.zip').write_text('user patches')

    _, ini = await _configure(pcsx2)

    assert ini['UI']['Theme'] == 'kept'
    assert not ini.has_option('UI', 'MainWindowGeometry')
    assert not ini.has_option('USB1', 'Type')
    assert not ini.has_option('USB1', 'guncon2_C')
    assert not ini.has_section('Pad5')
    assert not (_INI_PATH.parent / 'GS.ini').exists()
    assert (pcsx2.bios_dir / 'patches.zip').read_text() == 'user patches'


@pytest.mark.launch_config_user_settings({'pcsx2_gfxbackend': '14'})
@pytest.mark.parametrize(
    ('gpu', 'renderer', 'adapter'),
    [
        (None, '-1', None),
        ({'active_discrete_gpu': None}, '14', '(Default)'),
        ({'active_discrete_gpu': 'Radeon'}, '14', 'Radeon'),
    ],
    ids=['no vulkan', 'no discrete gpu', 'discrete gpu'],
)
async def test_vulkan(
    mocker: MockerFixture, pcsx2: Pcsx2, gpu: dict[str, str | None] | None, renderer: str, adapter: str | None
) -> None:
    if gpu is not None:
        discrete = None
        if gpu['active_discrete_gpu'] is not None:
            discrete = mocker.Mock()
            discrete.name = gpu['active_discrete_gpu']
        mocker.patch.object(emulator, 'get_vulkan_info', return_value=mocker.Mock(active_discrete_gpu=discrete))

    _, ini = await _configure(pcsx2)

    assert ini['EmuCore/GS']['Renderer'] == renderer
    assert ini['EmuCore/GS'].get('Adapter') == adapter


@pytest.mark.parametrize(
    ('launch_config_user_settings', 'pads', 'port1', 'port2', 'sections'),
    [
        ({}, 3, 'false', 'false', ['Pad1', 'Pad2']),
        ({'pcsx2_multitap': '4'}, 2, 'false', 'false', ['Pad1', 'Pad2']),
        # Pad2 is the second port, so the multitap on the first one continues at Pad3
        ({'pcsx2_multitap': '4'}, 5, 'true', 'false', ['Pad1', 'Pad3', 'Pad4', 'Pad5']),
        ({'pcsx2_multitap': '8'}, 3, 'true', 'false', ['Pad1', 'Pad3', 'Pad4']),
        ({'pcsx2_multitap': '8'}, 5, 'true', 'true', ['Pad1', 'Pad2', 'Pad3', 'Pad4', 'Pad5']),
    ],
)
async def test_multitap(pcsx2: Pcsx2, pads: int, port1: str, port2: str, sections: list[str]) -> None:
    pcsx2.controllers = [_controller(index) for index in range(pads)]

    _, ini = await _configure(pcsx2)

    assert (ini['Pad']['MultitapPort1'], ini['Pad']['MultitapPort2']) == (port1, port2)
    assert [section for section in ini.sections() if section.startswith('Pad') and section != 'Pad'] == sections
    assert [ini[section]['Cross'] for section in sections] == [
        f'SDL-{index}/FaceSouth' for index in range(len(sections))
    ]


@pytest.mark.parametrize(
    ('guids', 'enhanced'),
    [
        ([_DUALSHOCK_4], 'true'),
        (['guid'], 'false'),
        ([_DUALSHOCK_4, 'guid'], 'true'),
        (['guid', _DUALSHOCK_4], 'true'),
    ],
)
async def test_enhanced_mode_for_sony_pads(pcsx2: Pcsx2, guids: list[str], enhanced: str) -> None:
    pcsx2.controllers = [_controller(index, guid=guid) for index, guid in enumerate(guids)]

    _, ini = await _configure(pcsx2)

    assert ini['InputSources']['SDLControllerEnhancedMode'] == enhanced


@pytest.mark.launch_config_user_settings({'use_guns': '1', 'controllers.pedals2': 'x'})
@pytest.mark.parametrize(
    ('guns', 'metadata', 'usb1', 'usb2'),
    [(1, {}, 'Keyboard/C', None), (2, {}, 'Keyboard/C', 'Keyboard/X'), (1, {'gun_gun1port': '2'}, None, 'Keyboard/X')],
    ids=['one gun', 'two guns', 'one gun on port 2'],
)
async def test_guns(
    mocker: MockerFixture, pcsx2: Pcsx2, guns: int, metadata: dict[str, str], usb1: str | None, usb2: str | None
) -> None:
    pcsx2.guns = [mocker.Mock(node=f'/dev/input/event{index}') for index in range(guns)]
    pcsx2.metadata = metadata

    _, ini = await _configure(pcsx2)

    assert ini.get('USB1', 'guncon2_C', fallback=None) == usb1
    assert ini.get('USB2', 'guncon2_C', fallback=None) == usb2


@pytest.mark.launch_config_user_settings({'use_wheels': '1', 'pcsx2_wheel_type': 'DrivingForce'})
async def test_wheel(mocker: MockerFixture, pcsx2: Pcsx2) -> None:
    pcsx2.controllers = [
        _controller(
            0,
            ('b', 'button', '0', '1'),
            ('up', 'hat', '0', '1'),
            ('joystick1left', 'axis', '0', '-1'),
            ('r2', 'axis', '2', '-1'),
        )
    ]
    pcsx2.wheels = {'/dev/input/event0': mocker.Mock()}

    command, ini = await _configure(pcsx2)

    usb = ini['USB1']
    assert (usb['Type'], usb['Pad_subtype']) == ('Pad', '0')
    assert usb['Pad_Cross'] == 'SDL-0/Button21'
    assert usb['Pad_DPadUp'] == 'SDL-0/Hat0North'
    assert usb['Pad_SteeringLeft'] == 'SDL-0/-Axis6'
    assert usb['Pad_SteeringRight'] == 'SDL-0/+Axis6'
    assert usb['Pad_Throttle'] == 'SDL-0/FullAxis8~'
    assert 'SDL_GAMECONTROLLERCONFIG' not in command.env


@pytest.mark.parametrize(
    ('usb_type', 'subtype', 'kept'),
    [('Pad', '0', False), ('Pad', '1', False), ('Pad', '3', False), ('Pad', '2', True), ('Msd', '0', True)],
    ids=['DrivingForce', 'DrivingForcePro', 'GTForce', 'other wheel', 'other device'],
)
async def test_wheel_of_a_previous_game_is_removed(pcsx2: Pcsx2, usb_type: str, subtype: str, kept: bool) -> None:
    _INI_PATH.parent.mkdir(parents=True)
    _INI_PATH.write_text(''.join(f'[{usb}]\nType = {usb_type}\nPad_subtype = {subtype}\n' for usb in ('USB1', 'USB2')))

    _, ini = await _configure(pcsx2)

    assert [ini.has_option(usb, 'Type') for usb in ('USB1', 'USB2')] == [kept, kept]


@pytest.mark.launch_config_user_settings(
    {'retroachievements': '1', 'retroachievements.username': 'player', 'retroachievements.hardcore': '1'}
)
async def test_retroachievements(pcsx2: Pcsx2) -> None:
    _, ini = await _configure(pcsx2)

    achievements = ini['Achievements']
    assert (achievements['Enabled'], achievements['Username']) == ('true', 'player')
    assert (achievements['ChallengeMode'], achievements['EncoreMode']) == ('true', 'false')
