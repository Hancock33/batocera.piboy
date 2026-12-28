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

"""Bring CPU cores online or offline: all of them in game, fewer while idle in the menus."""

from __future__ import annotations

import logging
import sys
from pathlib import Path
from typing import TYPE_CHECKING, Final, Literal

from .key_value_config import KeyValueConfig
from .paths import BATOCERA_CONF
from .power import apply_current_power_mode
from .sysfs import read_sysfs, write_sysfs

if TYPE_CHECKING:
    from collections.abc import Mapping

_logger: Final = logging.getLogger(__name__)

CPU_DIR: Final = Path('/sys/devices/system/cpu')
# shared with the cycle hotkey so a press continues from what was last applied
STATE_FILE: Final = Path('/var/run/batocera-cpucores.state')
IDLE_SETTING: Final = 'cpucores_idle'

type CpuCoresMode = Literal['min', 'mid', 'max']
CPU_CORES_MODES: Final[tuple[CpuCoresMode, ...]] = ('min', 'mid', 'max')
_NEXT_MODE: Final[Mapping[CpuCoresMode, CpuCoresMode]] = {'min': 'mid', 'mid': 'max', 'max': 'min'}
_MIN_CORES: Final = 2


def cpu_cores_mode(value: str | None, /) -> CpuCoresMode | None:
    return value if value in CPU_CORES_MODES else None


def _cores() -> list[int]:
    return sorted(int(path.name[3:]) for path in CPU_DIR.glob('cpu[0-9]*') if path.name[3:].isdigit())


def _capacity(cpu: int, /) -> int:
    value = read_sysfs(CPU_DIR / f'cpu{cpu}' / 'cpu_capacity')
    return int(value) if value is not None and value.isdigit() else 0


def cores_to_keep(mode: CpuCoresMode, cores: list[int], /) -> frozenset[int]:
    """The cores left online: cores that cannot be hotplugged always stay, then the fastest cores by capacity."""
    count = len(cores)
    match mode:
        case 'max':
            return frozenset(cores)
        case 'mid':
            target = max(_MIN_CORES, (count + 1) // 2)
        case 'min':
            target = _MIN_CORES

    fixed = [cpu for cpu in cores if not (CPU_DIR / f'cpu{cpu}' / 'online').exists()]
    pluggable = sorted((cpu for cpu in cores if cpu not in fixed), key=lambda cpu: (-_capacity(cpu), cpu))
    return frozenset(fixed + pluggable[: max(0, target - len(fixed))])


def apply_cpu_cores(mode: CpuCoresMode, /) -> None:
    cores = _cores()
    keep = cores_to_keep(mode, cores)
    pluggable = [cpu for cpu in cores if (CPU_DIR / f'cpu{cpu}' / 'online').exists()]

    # bring cores up before taking others down, so the set never shrinks below the target
    for cpu in (cpu for cpu in pluggable if cpu in keep):
        write_sysfs(CPU_DIR / f'cpu{cpu}' / 'online', '1')
    for cpu in (cpu for cpu in pluggable if cpu not in keep):
        write_sysfs(CPU_DIR / f'cpu{cpu}' / 'online', '0')

    _logger.debug('cpu cores %s: online %s', mode, sorted(keep))
    try:
        STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
        STATE_FILE.write_text(mode)
    except OSError:
        _logger.warning('cannot save the cpu cores mode to %s', STATE_FILE)


def current_cpu_cores_mode() -> CpuCoresMode:
    return cpu_cores_mode(read_sysfs(STATE_FILE)) or 'max'


def idle_cpu_cores_mode(settings: Mapping[str, str] | None = None, /) -> CpuCoresMode:
    """The mode for the menus: the global setting, else all cores (the behaviour without the option)."""
    if settings is None:
        settings = KeyValueConfig(BATOCERA_CONF).section('global')

    return cpu_cores_mode(settings.get(IDLE_SETTING)) or 'max'


def _switch_cpu_cores(mode: CpuCoresMode, /) -> None:
    apply_cpu_cores(mode)
    # an offline core refuses a governor and comes back with its old one
    apply_current_power_mode()


def main() -> None:
    args = [arg.lower() for arg in sys.argv[1:]]

    match args:
        case [] | ['idle']:
            _switch_cpu_cores(idle_cpu_cores_mode())
        case ['toggle']:
            _switch_cpu_cores(_NEXT_MODE[current_cpu_cores_mode()])
        case ['get']:
            print(current_cpu_cores_mode())
        case [mode] if (cores_mode := cpu_cores_mode(mode)) is not None:
            _switch_cpu_cores(cores_mode)
        case _:
            print(f'Usage: {sys.argv[0]} [idle|toggle|get|min|mid|max]', file=sys.stderr)
            sys.exit(1)
