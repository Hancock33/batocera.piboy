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
import xml.etree.ElementTree as ET
from typing import TYPE_CHECKING, Final

from ..paths import ES_SYSTEMS, ES_THEMES_DIRS

if TYPE_CHECKING:
    from pathlib import Path

    from .es_settings import ESSettings

_logger: Final = logging.getLogger(__name__)

_DEFAULT_THEME: Final = 'es-theme-carbon'


def _theme_name(system: str, /) -> str:
    """Return the name the themes use for a system, which can differ from its own (lynx is atarilynx)."""
    try:
        for node in ET.parse(ES_SYSTEMS).iterfind('system'):
            if node.findtext('name') == system:
                return node.findtext('theme') or system
    except (OSError, ET.ParseError):
        _logger.debug('Failed to read %s', ES_SYSTEMS)

    return system


def find_theme_background(system: str, es_settings: ESSettings, /) -> Path | None:
    """Return the background image of a system in the current ES theme, if the theme has one."""
    theme_set = es_settings.get_str('ThemeSet') or _DEFAULT_THEME
    region = es_settings.get_str('ThemeRegionName')
    name = f'{_theme_name(system)}.jpg'

    for themes_dir in ES_THEMES_DIRS:
        theme_dir = themes_dir / theme_set
        if not theme_dir.is_dir():
            continue

        art_dir = theme_dir / 'art' / 'background'
        candidates = [art_dir / region / name] if region else []
        candidates.append(art_dir / name)
        return next((path for path in candidates if path.is_file()), None)

    return None
