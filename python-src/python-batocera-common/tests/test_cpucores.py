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

from batocera_common.cpucores import (
    CPU_DIR,
    STATE_FILE,
    apply_cpu_cores,
    current_cpu_cores_mode,
    idle_cpu_cores_mode,
    main,
)
from batocera_common.paths import BATOCERA_CONF

if TYPE_CHECKING:
    from collections.abc import Callable, Sequence
    from pathlib import Path
    from unittest.mock import Mock

    from pytest_mock import MockerFixture

pytestmark = pytest.mark.usefixtures('fake_fs')


def _write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content)


def _cpus(count: int, *, capacities: Sequence[int] | None = None, fixed: Sequence[int] = (0,)) -> None:
    for cpu in range(count):
        (CPU_DIR / f'cpu{cpu}').mkdir(parents=True, exist_ok=True)
        if cpu not in fixed:
            _write(CPU_DIR / f'cpu{cpu}' / 'online', '1\n')
        if capacities is not None:
            _write(CPU_DIR / f'cpu{cpu}' / 'cpu_capacity', f'{capacities[cpu]}\n')
    (CPU_DIR / 'cpufreq').mkdir(parents=True, exist_ok=True)


def _online() -> set[int]:
    return {
        int(path.name[3:])
        for path in CPU_DIR.glob('cpu[0-9]*')
        if not (path / 'online').exists() or (path / 'online').read_text().strip() == '1'
    }


class TestApplyCpuCores:
    def test_min_keeps_two_cores(self) -> None:
        _cpus(8)
        apply_cpu_cores('min')
        assert _online() == {0, 1}
        assert STATE_FILE.read_text() == 'min'

    def test_mid_keeps_half_rounded_up(self) -> None:
        _cpus(6)
        apply_cpu_cores('mid')
        assert _online() == {0, 1, 2}

    def test_mid_never_below_two(self) -> None:
        _cpus(3)
        apply_cpu_cores('mid')
        assert _online() == {0, 1}

    def test_max_brings_every_core_back(self) -> None:
        _cpus(8)
        apply_cpu_cores('min')
        apply_cpu_cores('max')
        assert _online() == set(range(8))

    def test_min_keeps_the_fast_cores_on_big_little(self) -> None:
        _cpus(8, capacities=[400, 400, 400, 400, 1024, 1024, 1024, 1024])
        apply_cpu_cores('min')
        # cpu0 cannot be hotplugged, so it stays alongside the fastest core
        assert _online() == {0, 4}

    def test_all_cores_hotpluggable(self) -> None:
        _cpus(4, fixed=())
        apply_cpu_cores('min')
        assert _online() == {0, 1}


class TestModes:
    def test_current_defaults_to_max(self) -> None:
        assert current_cpu_cores_mode() == 'max'

    def test_idle_defaults_to_max(self) -> None:
        assert idle_cpu_cores_mode({}) == 'max'

    def test_idle_ignores_unknown_values(self) -> None:
        assert idle_cpu_cores_mode({'cpucores_idle': 'bogus'}) == 'max'

    def test_idle_reads_batocera_conf(self) -> None:
        _write(BATOCERA_CONF, 'global.cpucores_idle=min\n')
        assert idle_cpu_cores_mode() == 'min'


class TestMain:
    @pytest.fixture(autouse=True)
    def apply_current_power_mode(self, mocker: MockerFixture) -> Mock:
        return mocker.patch('batocera_common.cpucores.apply_current_power_mode')

    @pytest.fixture
    def run_main(self, mocker: MockerFixture) -> Callable[..., None]:
        def _run(*argv: str) -> None:
            mocker.patch('sys.argv', ['batocera-cpucores', *argv])
            main()

        return _run

    def test_idle_applies_the_setting(self, run_main: Callable[..., None]) -> None:
        _cpus(8)
        _write(BATOCERA_CONF, 'global.cpucores_idle=mid\n')
        run_main('idle')
        assert _online() == {0, 1, 2, 3}

    def test_toggle_cycles(self, run_main: Callable[..., None]) -> None:
        _cpus(8)
        run_main('toggle')
        assert current_cpu_cores_mode() == 'min'
        run_main('toggle')
        assert current_cpu_cores_mode() == 'mid'
        run_main('toggle')
        assert current_cpu_cores_mode() == 'max'
        assert _online() == set(range(8))

    @pytest.mark.parametrize('arg', ['idle', 'toggle', 'max'])
    def test_power_mode_is_reapplied_once_the_cores_are_online(
        self, run_main: Callable[..., None], apply_current_power_mode: Mock, arg: str
    ) -> None:
        _cpus(8)
        apply_cpu_cores('mid')
        online: list[set[int]] = []
        apply_current_power_mode.side_effect = lambda: online.append(_online())

        run_main(arg)

        # idle defaults to every core, and mid toggles to max
        assert online == [set(range(8))]

    def test_get(
        self, run_main: Callable[..., None], apply_current_power_mode: Mock, capsys: pytest.CaptureFixture[str]
    ) -> None:
        run_main('get')
        assert capsys.readouterr().out == 'max\n'
        apply_current_power_mode.assert_not_called()

    def test_bad_argument(self, run_main: Callable[..., None]) -> None:
        with pytest.raises(SystemExit):
            run_main('lots')
