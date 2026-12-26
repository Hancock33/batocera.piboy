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
import os
import subprocess
from dataclasses import dataclass, field
from importlib.util import find_spec
from pathlib import Path
from threading import Lock, Timer
from typing import Final

_logger: Final = logging.getLogger(__name__)

_LOADING_BIN: Final = Path('/usr/bin/batocera-loading')

# Most games start faster than this, a screen would only flash
_DELAY: Final = 1.5


def loading_screen_available() -> bool:
    # pygame is not built for every board
    return _LOADING_BIN.exists() and find_spec('pygame') is not None


@dataclass(slots=True)
class LoadingScreen:
    """Shows batocera-loading once a launch takes longer than the delay.

    The first line of the status file is the state, "step" or "launch", the second one the text to show.
    """

    delay: float = _DELAY
    command: tuple[str | Path, ...] = (_LOADING_BIN,)
    status_path: Path = field(default_factory=lambda: Path(f'/var/run/batocera-loading.{os.getpid()}'))

    _timer: Timer | None = field(init=False, default=None)
    _proc: subprocess.Popen[bytes] | None = field(init=False, default=None)
    _lock: Lock = field(init=False, default_factory=Lock)

    def start(self, title: str, system: str, logo: Path | None = None) -> None:
        try:
            self._write('step', 'Preparing the game')
        except OSError:
            _logger.exception('Failed to prepare the loading screen')
            return

        # A thread, as configuring an emulator can block the event loop for longer than the delay
        self._timer = Timer(self.delay, self._open, (title, system, logo or ''))
        self._timer.daemon = True
        self._timer.start()

    def step(self, text: str, /) -> None:
        self._update('step', text)

    def launch(self) -> None:
        """The emulator is about to start: the screen closes by itself once its window shows up."""
        with self._lock:
            # Opening the screen from now on could cover the game
            if self._timer is not None:
                self._timer.cancel()
                if self._proc is None:
                    self._timer = None

        self._update('launch', 'Starting the game')

    def stop(self) -> None:
        with self._lock:
            if self._timer is not None:
                self._timer.cancel()
                self._timer = None
            proc, self._proc = self._proc, None

        if proc is not None:
            proc.terminate()
            try:
                proc.wait(timeout=1)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()

        self.status_path.unlink(missing_ok=True)

    def _open(self, *args: str | Path) -> None:
        with self._lock:
            # cancelled while waiting for the lock
            if self._timer is None:
                return

            try:
                # no inherited stdio, ES waits for the end of the pipes of the launcher
                self._proc = subprocess.Popen(
                    [*self.command, self.status_path, *args],
                    stdin=subprocess.DEVNULL,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
            except OSError:
                _logger.exception('Failed to open the loading screen')

    def _update(self, state: str, text: str, /) -> None:
        if self._timer is None:
            return

        try:
            self._write(state, text)
        except OSError:
            _logger.exception('Failed to update the loading screen')

    def _write(self, state: str, text: str, /) -> None:
        # replaced in one go, so the screen never reads half a status
        temporary = self.status_path.with_name(f'{self.status_path.name}.new')
        temporary.write_text(f'{state}\n{text}\n', encoding='utf-8')
        temporary.replace(self.status_path)
