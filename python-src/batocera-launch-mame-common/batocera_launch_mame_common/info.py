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

import json
import logging
import xml.etree.ElementTree as ET
from typing import Final

from batocera_common.asyncio import run
from batocera_common.paths import CACHE
from batocera_launch import BatoceraException

from .paths import MAME_BIN_DIR

_logger: Final = logging.getLogger(__name__)

_MAME: Final = MAME_BIN_DIR / 'mame'
_ROTATION_CACHE: Final = CACHE / 'mame' / 'rotation.json'


def _get_mame_id() -> str:
    # another MAME build may describe its machines differently
    stat = _MAME.stat()
    return f'{stat.st_size}-{int(stat.st_mtime)}'


def _load_rotations(mame_id: str, /) -> dict[str, int]:
    try:
        cache = json.loads(_ROTATION_CACHE.read_text())
        return dict(cache['rotations']) if cache['mame'] == mame_id else {}
    except FileNotFoundError:
        return {}
    except Exception:
        _logger.warning('Ignoring the broken file %s', _ROTATION_CACHE)
        return {}


async def _read_machine_rotation(machine: str, /) -> int:
    try:
        result = await run(_MAME, '-listxml', machine, check=True, text=True)
    except Exception as e:
        raise BatoceraException(f'mame -listxml {machine} failed') from e

    # vector screens have no width or height
    display = next(ET.fromstring(result.stdout).iter('display'), None)

    if display is None:
        raise BatoceraException('Display element not found')

    return int(display.get('rotate', '0'))


async def get_machine_rotation(machine: str, /) -> int:
    """Return the rotation of the first screen of the machine.

    Starting MAME to ask for it is slow, so the answer is kept for the next launch.
    """
    mame_id = _get_mame_id()
    rotations = _load_rotations(mame_id)

    if machine not in rotations:
        rotations[machine] = await _read_machine_rotation(machine)

        try:
            _ROTATION_CACHE.parent.mkdir(parents=True, exist_ok=True)
            _ROTATION_CACHE.write_text(json.dumps({'mame': mame_id, 'rotations': rotations}))
        except OSError:
            _logger.warning('Could not write %s', _ROTATION_CACHE)

    return rotations[machine]
