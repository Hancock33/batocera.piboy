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

from pathlib import Path

import pytest

from batocera_launch_mame_common import autorun, mame_control_scheme, mame_controls, mess_system_info


@pytest.fixture(autouse=True)
def mame_data_dir(monkeypatch: pytest.MonkeyPatch) -> Path:
    """Use the data files of this package instead of the installed ones."""
    resources = Path(__file__).parents[1] / 'resources'
    for module in (autorun, mame_control_scheme, mame_controls, mess_system_info):
        monkeypatch.setattr(module, 'MAME_DATA_DIR', resources)
    return resources
