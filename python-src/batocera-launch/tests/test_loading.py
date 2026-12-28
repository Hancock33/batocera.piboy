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

import sys
from typing import TYPE_CHECKING

from batocera_launch.loading import LoadingScreen

if TYPE_CHECKING:
    from pathlib import Path

_SLEEP = (sys.executable, '-c', 'import time; time.sleep(30)')


def _loading(tmp_path: Path) -> LoadingScreen:
    return LoadingScreen(command=_SLEEP, status_path=tmp_path / 'status')


def test_stays_open_while_the_emulator_starts(tmp_path: Path) -> None:
    loading = _loading(tmp_path)
    loading.start('Game', 'System')
    proc = loading._proc
    assert proc is not None

    loading.step('Configuring')
    assert loading.status_path.read_text() == 'step\nConfiguring\n'
    loading.launch()
    assert loading.status_path.read_text().startswith('launch\n')
    assert proc.poll() is None

    loading.stop()
    assert proc.poll() is not None
    assert list(tmp_path.iterdir()) == []


def test_unused_screen_writes_nothing(tmp_path: Path) -> None:
    loading = _loading(tmp_path)
    loading.step('Configuring')
    loading.launch()
    loading.stop()
    assert list(tmp_path.iterdir()) == []


def test_missing_command_does_not_fail_the_launch(tmp_path: Path) -> None:
    loading = LoadingScreen(command=(tmp_path / 'missing',), status_path=tmp_path / 'status')
    loading.start('Game', 'System')
    loading.launch()
    loading.stop()
    assert list(tmp_path.iterdir()) == []
