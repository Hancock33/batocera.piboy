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

import configparser
from typing import TYPE_CHECKING, Literal

import pytest
from batocera_launch_flycast.controllers import generate_controller_config, generate_keyboard_config

from batocera_launch.devices.controller import Controller
from batocera_launch.devices.input import Input

if TYPE_CHECKING:
    from pathlib import Path


def _bindings(
    mapping_dir: Path, type: Literal['dreamcast', 'arcade'], /, *inputs: tuple[str, str, str, str]
) -> tuple[list[str], list[str]]:
    controller = Controller(
        name='Pad',
        type='joystick',
        guid='guid',
        player_number=1,
        index=0,
        real_name='Real Pad',
        device_path='/dev/input/event0',
        button_count=10,
        hat_count=1,
        axis_count=6,
        inputs_=[(name, Input(name=name, type=kind, id=id, value=value)) for name, kind, id, value in inputs],
    )
    generate_controller_config(mapping_dir, controller, type)

    config = configparser.ConfigParser(interpolation=None)
    suffix = '_arcade' if type == 'arcade' else ''
    config.read(mapping_dir / f'SDL_Real Pad{suffix}.cfg')
    analog, digital = config['analog'], config['digital']
    # the bindings must be numbered from 0 without gaps
    assert list(analog) == [f'bind{index}' for index in range(len(analog))]
    assert list(digital) == [f'bind{index}' for index in range(len(digital))]
    return list(analog.values()), list(digital.values())


@pytest.mark.parametrize(
    ('type', 'expected'),
    [
        ('dreamcast', ['0:btn_a', '3:btn_x']),
        ('arcade', ['0:btn_a', '3:btn_c', '4:btn_y', '6:btn_d']),
    ],
)
def test_buttons(tmp_path: Path, type: Literal['dreamcast', 'arcade'], expected: list[str]) -> None:
    analog, digital = _bindings(
        tmp_path,
        type,
        ('b', 'button', '0', '1'),
        ('y', 'button', '3', '1'),
        ('pageup', 'button', '4', '1'),
        ('select', 'button', '6', '1'),
    )
    assert analog == []
    assert digital == expected


def test_hat_uses_sdl_codes(tmp_path: Path) -> None:
    _, digital = _bindings(
        tmp_path,
        'dreamcast',
        ('up', 'hat', '0', '1'),
        ('down', 'hat', '0', '4'),
        ('left', 'hat', '0', '8'),
        ('right', 'hat', '0', '2'),
    )
    assert digital == ['256:btn_dpad1_up', '257:btn_dpad1_down', '258:btn_dpad1_left', '259:btn_dpad1_right']


def test_axes_bind_both_directions(tmp_path: Path) -> None:
    analog, _ = _bindings(
        tmp_path,
        'dreamcast',
        ('joystick1left', 'axis', '0', '-1'),
        ('joystick2up', 'axis', '4', '-1'),
        ('up', 'axis', '7', '-1'),
    )
    assert analog == [
        '0-:btn_analog_left',
        '0+:btn_analog_right',
        '4-:axis2_up',
        '4+:axis2_down',
        '7-:btn_dpad1_up',
        '7+:btn_dpad1_down',
    ]


def test_triggers_use_the_positive_axis(tmp_path: Path) -> None:
    analog, digital = _bindings(tmp_path, 'dreamcast', ('l2', 'axis', '2', '1'), ('r2', 'button', '7', '1'))
    assert analog == ['2+:axis_trigger_left']
    assert digital == ['7:btn_trigger_right']


def test_keyboard(tmp_path: Path) -> None:
    generate_keyboard_config(tmp_path / 'mappings')

    config = configparser.ConfigParser(interpolation=None)
    config.read(tmp_path / 'mappings' / 'SDL_Keyboard.cfg')
    assert config['digital']['bind12'] == '43:btn_menu'
    assert config['emulator']['mapping_name'] == 'Keyboard'
