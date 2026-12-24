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
from xml.dom import minidom

import pytest

from batocera_common.paths import CONFIGS
from batocera_launch.emulators import cemu
from batocera_launch.emulators.cemu import Cemu

if TYPE_CHECKING:
    from pytest_mock import MockerFixture

    from batocera_launch import SystemConfig

pytestmark = [pytest.mark.launch_config_emulator('cemu'), pytest.mark.launch_config_system('wiiu')]


@pytest.mark.usefixtures('fake_fs')
@pytest.mark.parametrize(
    ('content', 'warned'),
    [('<content><my_setting>1</my_setting></content>', False), ('<content><my_setting>', True), ('', True)],
    ids=['good', 'truncated', 'empty'],
)
async def test_damaged_settings_are_logged(
    caplog: pytest.LogCaptureFixture, mocker: MockerFixture, launch_config: SystemConfig, content: str, warned: bool
) -> None:
    mocker.patch.object(cemu, 'get_vulkan_info', return_value=None)
    mocker.patch('subprocess.run', return_value=mocker.Mock(stdout=b'device'))
    settings = CONFIGS / 'cemu' / 'settings.xml'
    settings.parent.mkdir(parents=True)
    settings.write_text(content)

    await Cemu(config=launch_config, profiler=mocker.Mock())._write_settings_xml()

    assert ('Could not read' in caplog.text) is warned
    written = minidom.parse(str(settings))
    assert len(written.getElementsByTagName('check_update')) == 1
    assert len(written.getElementsByTagName('my_setting')) == (0 if warned else 1)


@pytest.mark.parametrize(
    ('lang', 'expected'),
    [('fr_FR', 2), ('fr_CA', 2), ('pt_BR', 9), ('zh_CN', 6), ('zh_TW', 11), ('en_GB', 1), ('sv_SE', 1), ('C', 1)],
)
def test_regional_languages(lang: str, expected: int) -> None:
    assert cemu._cemu_lang(lang) == expected
