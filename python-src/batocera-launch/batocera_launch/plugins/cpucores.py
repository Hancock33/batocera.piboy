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

from typing import TYPE_CHECKING

from batocera_common.cpucores import CpuCoresMode, apply_cpu_cores, cpu_cores_mode, idle_cpu_cores_mode
from batocera_common.power import apply_power_mode, global_power_mode

from ..plugin_manager import HookContext, Plugin
from .power import resolve_power_mode

if TYPE_CHECKING:
    from ..config.config import SystemConfig


def game_cpu_cores_mode(config: SystemConfig, /) -> CpuCoresMode:
    """A user's choice wins; the launch default only counts for the emulator and core it was set for."""
    for settings in (config.system_settings, config.global_settings):
        if (mode := cpu_cores_mode(settings.get('cpucores'))) is not None:
            return mode

    defaults = config.system_defaults
    if config.emulator == defaults.get('emulator') and config.raw_core == defaults.get('core'):
        return cpu_cores_mode(defaults.get('cpucores')) or 'max'

    # another emulator may be far heavier than the one the light default was chosen for
    return 'max'


class CpuCoresPlugin(Plugin):
    def start(self, context: HookContext, /) -> None:
        apply_cpu_cores(game_cpu_cores_mode(context.config))
        # plugins run together: the power mode plugin may have run while these cores were still offline
        apply_power_mode(resolve_power_mode(context.config))

    def stop(self, context: HookContext, /) -> None:
        # also undoes a press of the cycle hotkey during the game
        apply_cpu_cores(idle_cpu_cores_mode(context.config.global_settings))
        apply_power_mode(global_power_mode(context.config.global_settings))
