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

import xml.etree.ElementTree as ET
from typing import TYPE_CHECKING

import pytest

from batocera_launch.config import es_theme
from batocera_launch.config.es_settings import ESSettings

if TYPE_CHECKING:
    from pathlib import Path


def _settings(**values: str) -> ESSettings:
    root = ET.Element('config')
    for name, value in values.items():
        ET.SubElement(root, 'string', name=name, value=value)
    return ESSettings(document=ET.ElementTree(root))


def _image(themes: Path, theme: str, name: str) -> Path:
    path = themes / theme / 'art' / 'background' / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.touch()
    return path


@pytest.fixture
def themes(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> tuple[Path, Path]:
    systems = tmp_path / 'es_systems.cfg'
    systems.write_text(
        '<systemList><system><name>lynx</name><theme>atarilynx</theme></system></systemList>', encoding='utf-8'
    )
    dirs = (tmp_path / 'user', tmp_path / 'system')
    monkeypatch.setattr(es_theme, 'ES_SYSTEMS', systems)
    monkeypatch.setattr(es_theme, 'ES_THEMES_DIRS', dirs)
    return dirs


def test_uses_the_theme_name_of_the_system(themes: tuple[Path, Path]) -> None:
    image = _image(themes[1], 'es-theme-carbon', 'atarilynx.jpg')
    assert es_theme.find_theme_background('lynx', _settings()) == image


def test_prefers_the_region_and_the_user_theme(themes: tuple[Path, Path]) -> None:
    _image(themes[1], 'mine', 'snes.jpg')
    plain = _image(themes[0], 'mine', 'snes.jpg')
    us = _image(themes[0], 'mine', 'us/snes.jpg')
    assert es_theme.find_theme_background('snes', _settings(ThemeSet='mine', ThemeRegionName='us')) == us
    assert es_theme.find_theme_background('snes', _settings(ThemeSet='mine', ThemeRegionName='eu')) == plain


def test_no_background(themes: tuple[Path, Path]) -> None:
    _image(themes[1], 'es-theme-carbon', 'snes.jpg')
    assert es_theme.find_theme_background('nes', _settings()) is None
    assert es_theme.find_theme_background('snes', _settings(ThemeSet='missing')) is None
