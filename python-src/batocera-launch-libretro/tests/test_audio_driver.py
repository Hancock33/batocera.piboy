from __future__ import annotations

from typing import TYPE_CHECKING

import pytest

from batocera_launch.config.config import Config, SystemConfig
from batocera_launch.config.libretro import LibretroConfig
from batocera_launch.types import Resolution
from batocera_launch_libretro import Libretro
from batocera_launch_libretro.core import Core
from batocera_launch_libretro.libretro_info import LibretroInfo

if TYPE_CHECKING:
    from pathlib import Path

    from pytest_mock import MockerFixture


@pytest.mark.parametrize(
    ('option', 'expected'),
    [(None, 'pipewire'), ('alsa', 'alsa'), ('alsathread', 'alsa'), ('pipewire', 'pipewire')],
)
async def test_audio_driver(tmp_path: Path, mocker: MockerFixture, option: str | None, expected: str) -> None:
    custom_path = tmp_path / 'retroarchcustom.cfg'
    info = mocker.Mock(spec=LibretroInfo)
    info.get_bool.return_value = True
    info.get.return_value = 'deterministic'
    mocker.patch.object(Core, 'info', mocker.PropertyMock(return_value=info))
    config = Config({} if option is None else {'audio_driver': option})
    emulator = mocker.Mock(
        spec=Libretro,
        config=mocker.Mock(spec=SystemConfig, wraps=config, show_fps=False),
        controllers=[],
        es_settings=Config({}),
        resolution=Resolution(640, 480),
        render_config=Config({}),
        config_dir=tmp_path,
        saves_dir=tmp_path,
    )
    emulator.lr_core = Core(emulator)

    custom_config = LibretroConfig(custom_path, config)
    await Libretro.set_config(emulator, custom_config, 'gl', False)
    custom_config.write()

    assert LibretroConfig(custom_path, config).key_value_config['audio_driver'] == f'"{expected}"'
