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

import asyncio
from types import SimpleNamespace
from typing import TYPE_CHECKING

import pytest

from batocera_launch import BatoceraException
from batocera_launch_mame_common import info

if TYPE_CHECKING:
    from pathlib import Path

_XML = '<?xml version="1.0"?><mame><machine name="{}">{}</machine></mame>'


@pytest.fixture
def calls(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> list[str]:
    """Replace MAME, and return the machines it is asked for."""
    machines: list[str] = []

    async def run(_mame: Path, _option: str, machine: str, /, **_kwargs: object) -> SimpleNamespace:
        machines.append(machine)
        display = '' if machine == 'noscreen' else '<display type="raster" rotate="270"/><display rotate="0"/>'
        return SimpleNamespace(stdout=_XML.format(machine, display))

    (tmp_path / 'mame').write_text('build 1')
    monkeypatch.setattr(info, 'run', run)
    monkeypatch.setattr(info, '_MAME', tmp_path / 'mame')
    monkeypatch.setattr(info, '_ROTATION_CACHE', tmp_path / 'cache' / 'rotation.json')
    return machines


def _rotation(machine: str, /) -> int:
    return asyncio.run(info.get_machine_rotation(machine))


def test_rotation_is_read_once(calls: list[str]) -> None:
    assert [_rotation('pacman'), _rotation('pacman'), _rotation('galaga')] == [270, 270, 270]
    assert calls == ['pacman', 'galaga']


def test_another_mame_is_asked_again(calls: list[str], tmp_path: Path) -> None:
    _rotation('pacman')
    (tmp_path / 'mame').write_text('a newer build')
    _rotation('pacman')
    assert calls == ['pacman', 'pacman']


def test_broken_cache_is_replaced(calls: list[str], tmp_path: Path) -> None:
    (tmp_path / 'cache').mkdir()
    (tmp_path / 'cache' / 'rotation.json').write_text('{')
    assert [_rotation('pacman'), _rotation('pacman')] == [270, 270]
    assert calls == ['pacman']


def test_machine_without_screen(calls: list[str]) -> None:
    with pytest.raises(BatoceraException):
        _rotation('noscreen')
    assert calls == ['noscreen']
