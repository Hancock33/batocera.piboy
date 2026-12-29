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

from configparser import ConfigParser, Error, RawConfigParser
from typing import TYPE_CHECKING

from .fs import keep_damaged_copy

if TYPE_CHECKING:
    from pathlib import Path


class CaseSensitiveRawConfigParser(RawConfigParser):
    def optionxform(self, optionstr: str) -> str:
        return optionstr

    def read_or_reset(self, file: Path, /, encoding: str | None = None) -> bool:
        """Read a settings file the caller writes back, starting empty if it is damaged.

        Returns:
            False if the file was damaged; a copy of it is kept.
        """
        try:
            self.read(file, encoding)
        except (Error, UnicodeDecodeError) as e:
            keep_damaged_copy(file, e)
            self.clear()
            return False
        return True


class CaseSensitiveConfigParser(CaseSensitiveRawConfigParser, ConfigParser): ...
