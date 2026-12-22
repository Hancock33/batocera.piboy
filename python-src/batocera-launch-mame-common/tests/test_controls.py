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

import tomllib
import xml.etree.ElementTree as ET
from typing import TYPE_CHECKING

import pytest

from batocera_launch.devices.controller import Controller
from batocera_launch.devices.input import Input
from batocera_launch_mame_common.control_config import ControlConfig, get_input_definition
from batocera_launch_mame_common.mame_control_scheme import load_mame_control_scheme
from batocera_launch_mame_common.mame_controls import load_all_mame_control_mappings, load_mame_control_mapping

if TYPE_CHECKING:
    from pathlib import Path


def _controller(*inputs: tuple[str, str, str, str]) -> Controller:
    return Controller(
        name='Pad',
        type='joystick',
        guid='guid',
        player_number=1,
        index=1,
        real_name='Pad',
        device_path='/dev/input/event0',
        button_count=10,
        hat_count=1,
        axis_count=6,
        inputs_=[(name, Input(name=name, type=kind, id=id, value=value)) for name, kind, id, value in inputs],
    )


_PAD = _controller(
    ('a', 'button', '1', '1'),
    ('up', 'hat', '0', '1'),
    ('right', 'hat', '0', '2'),
    ('joystick1up', 'axis', '1', '-1'),
    ('joystick2left', 'axis', '3', '-1'),
    ('r2', 'axis', '5', '1'),
)


@pytest.mark.parametrize(
    ('group', 'controller_type', 'expected'),
    [
        ('capcom', 'auto', 'sfsnes'),
        ('capcom', 'megadrive', 'megadrive'),
        ('capcom', 'fightstick', 'sfstick'),
        ('mortal_kombat', 'snes', 'mksnes'),
        ('mortal_kombat', 'megadrive', 'mkmegadrive'),
        ('killer_instinct', 'auto', 'kisnes'),
        ('neogeo', 'auto', 'neomini'),
        ('twin_stick', 'auto', 'twinstick'),
        ('rotated_stick', 'auto', 'qbert'),
        # an explicit scheme wins over the game's
        ('capcom', 'neomini', 'neomini'),
    ],
)
def test_control_scheme(mame_data_dir: Path, group: str, controller_type: str, expected: str) -> None:
    rom = tomllib.loads((mame_data_dir / 'roms.toml').read_text())[group][0]
    assert load_mame_control_scheme(controller_type, rom) == expected


@pytest.mark.parametrize(
    ('controller_type', 'expected'), [('auto', 'default'), ('megadrive', 'mddefault'), ('fightstick', 'fightstick')]
)
def test_control_scheme_of_other_games(controller_type: str, expected: str) -> None:
    assert load_mame_control_scheme(controller_type, 'not a listed game') == expected


def test_control_scheme_override() -> None:
    assert load_mame_control_scheme('auto', 'hsf2', overrides={'capcom': {'auto': 'mksnes'}}) == 'mksnes'
    assert load_mame_control_scheme('snes', 'hsf2', overrides={'capcom': {'auto': 'mksnes'}}) == 'sfsnes'


def test_control_mappings() -> None:
    default = load_mame_control_mapping('default')
    assert load_mame_control_mapping('not a scheme') == default
    assert load_mame_control_mapping('sfsnes') != default

    assert load_all_mame_control_mappings('default') == (default, {}, {})
    _, guns, mouse = load_all_mame_control_mappings('default', use_guns=True, use_mouse=True)
    assert guns
    assert mouse


@pytest.mark.parametrize(
    ('key', 'expected'),
    [
        ('a', 'JOYCODE_2_BUTTON2'),
        ('up', 'JOYCODE_2_HAT1UP'),
        ('joystick1up', 'JOYCODE_2_YAXIS_UP_SWITCH OR JOYCODE_2_HAT1UP'),
        ('joystick2left', 'JOYCODE_2_RXAXIS_NEG_SWITCH OR '),
        ('r2', 'JOYCODE_2_RZAXIS_POS_SWITCH'),
    ],
)
def test_input_definition(key: str, expected: str) -> None:
    assert get_input_definition(_PAD, _PAD.inputs[key], key, False) == expected


def test_qbert_rotates_the_stick() -> None:
    assert (
        get_input_definition(_PAD, _PAD.inputs['joystick1up'], 'joystick1up', False, control_scheme='qbert')
        == 'JOYCODE_2_YAXIS_UP_SWITCH JOYCODE_2_XAXIS_RIGHT_SWITCH OR JOYCODE_2_HAT1UP JOYCODE_2_HAT1RIGHT'
    )


def test_wheel_pedals_sharing_an_axis() -> None:
    wheel = _controller(('l2', 'axis', '2', '1'), ('r2', 'axis', '2', '-1'))
    definitions = [get_input_definition(wheel, wheel.inputs[key], key, False, is_wheel=True) for key in ('l2', 'r2')]
    assert definitions == ['JOYCODE_2_ZAXIS_POS', 'JOYCODE_2_ZAXIS_NEG']


def test_control_config(tmp_path: Path) -> None:
    path = tmp_path / 'cfg' / 'default.cfg'
    path.parent.mkdir()
    path.write_text(
        '<mameconfig version="10"><system name="default">'
        '<input><port type="OLD"/></input><video><kept/></video></system></mameconfig>'
    )

    config = ControlConfig(path)
    config.initialize_crosshairs('enabled')
    config.add_port(
        _PAD, 1, 'BUTTON2', 'a', _PAD.inputs['a'], False, 'default', {'BUTTON2': 'BUTTON2'}, {}, False, False, 'c'
    )
    config.save()

    root = ET.parse(path).getroot()
    assert [port.get('type') for port in root.iter('port')] == ['P1_BUTTON2']
    assert [seq.text for seq in root.iter('newseq')] == ['JOYCODE_2_BUTTON2 OR GUNCODE_1_BUTTON2 OR KEYCODE_C']
    assert [crosshair.get('mode') for crosshair in root.iter('crosshair')] == ['1'] * 4
    assert root.find('system/video/kept') is not None


def test_control_config_replaces_a_broken_file(tmp_path: Path) -> None:
    path = tmp_path / 'default.cfg'
    path.write_text('<mameconfig')

    ControlConfig(path, 'pacman').save()

    system = ET.parse(path).getroot().find('system')
    assert system is not None
    assert system.get('name') == 'pacman'
