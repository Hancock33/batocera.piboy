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
import time
from typing import TYPE_CHECKING

from batocera_launch.loading import LoadingScreen

if TYPE_CHECKING:
    from pathlib import Path

_SLEEP = (sys.executable, '-c', 'import time; time.sleep(30)')


def _loading(tmp_path: Path, delay: float) -> LoadingScreen:
    return LoadingScreen(delay=delay, command=_SLEEP, status_path=tmp_path / 'status')


def _wait_for_process(loading: LoadingScreen) -> None:
    deadline = time.monotonic() + 5
    while loading._proc is None and time.monotonic() < deadline:
        time.sleep(0.01)
    assert loading._proc is not None


def test_fast_launch_never_opens(tmp_path: Path) -> None:
    loading = _loading(tmp_path, 0.2)
    loading.start('Game', 'System')
    loading.launch()
    time.sleep(0.4)
    assert loading._proc is None
    loading.stop()
    assert not loading.status_path.exists()


def test_slow_launch(tmp_path: Path) -> None:
    loading = _loading(tmp_path, 0)
    loading.start('Game', 'System')
    _wait_for_process(loading)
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
    loading = _loading(tmp_path, 0)
    loading.step('Configuring')
    loading.launch()
    loading.stop()
    assert list(tmp_path.iterdir()) == []


def test_missing_command_does_not_fail_the_launch(tmp_path: Path) -> None:
    loading = LoadingScreen(delay=0, command=(tmp_path / 'missing',), status_path=tmp_path / 'status')
    loading.start('Game', 'System')
    time.sleep(0.2)
    loading.launch()
    loading.stop()
    assert list(tmp_path.iterdir()) == []
