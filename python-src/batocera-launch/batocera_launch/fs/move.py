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
import shutil
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from pathlib import Path

_logger = logging.getLogger(__name__)


def move_files(source: Path, destination: Path, /, *patterns: str) -> None:
    """Move the matching files below source to the same place below destination.

    A file that already exists there is never replaced, the old one then stays where it is.
    """
    destination.mkdir(parents=True, exist_ok=True)

    for pattern in patterns:
        for old in sorted(source.glob(pattern)):
            new = destination / old.relative_to(source)
            if not old.is_file():
                continue
            if new.exists():
                _logger.warning('%s already exists, leaving %s in place', new, old)
                continue
            new.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(old, new)
