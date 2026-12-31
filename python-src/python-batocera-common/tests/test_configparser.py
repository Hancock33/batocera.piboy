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

import pytest

from batocera_common.configparser import (
    CaseSensitiveConfigParser,
    CaseSensitiveRawConfigParser,
)

if TYPE_CHECKING:
    from pathlib import Path


class TestCaseSensitiveRawConfigParser:
    def test_preserves_option_case_on_set_and_get(self) -> None:
        parser = CaseSensitiveRawConfigParser()
        parser.add_section('section')
        parser.set('section', 'MixedCaseKey', 'value')

        assert parser.get('section', 'MixedCaseKey') == 'value'
        assert parser.options('section') == ['MixedCaseKey']

    def test_preserves_option_case_when_reading_string(self) -> None:
        parser = CaseSensitiveRawConfigParser()
        parser.read_string('[section]\nMixedCaseKey = value\nAnother = 1\n')

        assert parser.options('section') == ['MixedCaseKey', 'Another']
        assert parser.get('section', 'MixedCaseKey') == 'value'

    def test_distinct_keys_with_different_case(self) -> None:
        parser = CaseSensitiveRawConfigParser()
        parser.add_section('section')
        parser.set('section', 'Key', 'one')
        parser.set('section', 'key', 'two')
        parser.set('section', 'KEY', 'three')

        assert parser.get('section', 'Key') == 'one'
        assert parser.get('section', 'key') == 'two'
        assert parser.get('section', 'KEY') == 'three'


class TestCaseSensitiveConfigParser:
    def test_preserves_option_case_on_set_and_get(self) -> None:
        parser = CaseSensitiveConfigParser()
        parser.add_section('section')
        parser.set('section', 'MixedCaseKey', 'value')

        assert parser.get('section', 'MixedCaseKey') == 'value'
        assert parser.options('section') == ['MixedCaseKey']

    def test_preserves_option_case_when_reading_string(self) -> None:
        parser = CaseSensitiveConfigParser()
        parser.read_string('[section]\nMixedCaseKey = value\nAnother = 1\n')

        assert parser.options('section') == ['MixedCaseKey', 'Another']
        assert parser.get('section', 'MixedCaseKey') == 'value'

    def test_supports_interpolation_with_case_sensitive_keys(self) -> None:
        parser = CaseSensitiveConfigParser()
        parser.read_string('[section]\nBase = hello\nGreeting = %(Base)s world\n')

        assert parser.get('section', 'Greeting') == 'hello world'


class TestReadOrReset:
    def test_reads_a_valid_file(self, tmp_path: Path) -> None:
        file = tmp_path / 'settings.ini'
        file.write_text('[Section]\nKey = value\n')
        parser = CaseSensitiveConfigParser(interpolation=None)

        assert parser.read_or_reset(file)
        assert parser.get('Section', 'Key') == 'value'
        assert not (tmp_path / 'settings.ini.damaged').exists()

    def test_missing_file(self, tmp_path: Path) -> None:
        parser = CaseSensitiveConfigParser(interpolation=None)

        assert parser.read_or_reset(tmp_path / 'settings.ini')
        assert parser.sections() == []

    @pytest.mark.parametrize('content', [b'\0' * 64, b'[Section]\nKey = value\nbro', b'[Section]\nKey = \xff\xfe\n'])
    def test_starts_empty_and_keeps_a_damaged_file(self, tmp_path: Path, content: bytes) -> None:
        file = tmp_path / 'settings.ini'
        file.write_bytes(content)
        parser = CaseSensitiveConfigParser(interpolation=None)

        assert not parser.read_or_reset(file, encoding='utf-8')
        assert parser.sections() == []
        assert (tmp_path / 'settings.ini.damaged').read_bytes() == content
