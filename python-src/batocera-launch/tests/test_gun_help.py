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

from typing import TYPE_CHECKING, Any

import pytest

from batocera_launch.draw import gun_help
from batocera_launch.types import Resolution

if TYPE_CHECKING:
    from pathlib import Path


@pytest.mark.parametrize(
    ('use_guns', 'guns', 'shown'),
    [(True, [object()], True), (False, [object()], False), (True, [], False), (False, [], False)],
)
def test_cached_help_is_only_for_gun_games_with_a_gun(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch, use_guns: bool, guns: Any, shown: bool
) -> None:
    help_path = tmp_path / 'gun_help.png'
    cache_path = tmp_path / 'gun_help_default.png'
    help_path.write_text('previous game')
    cache_path.write_text('cached')
    monkeypatch.setattr(gun_help, '_GUN_HELP_DIR', tmp_path)
    monkeypatch.setattr(gun_help, '_GUN_HELP_PATH', help_path)
    monkeypatch.setattr(gun_help, '_GUN_HELP_CACHE_PATH', cache_path)

    gun_help.generate_gun_help(use_guns, guns, {}, Resolution(1920, 1080))

    assert help_path.exists() is shown
