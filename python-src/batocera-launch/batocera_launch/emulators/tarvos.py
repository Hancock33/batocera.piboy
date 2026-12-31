from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.fs import keep_damaged_copy
from batocera_common.paths import BIOS, CONFIGS
from batocera_launch import Command, Emulator, HotkeysContext

_TARVOS_BIN: Final = Path('/usr/bin/tarvos')
# Keeps the old name: existing save states live here, and the path is patched into the emulator
_CONFIG_DIR: Final = CONFIGS / 'yabasanshiro'

# Real BIOS files for yaba_bios; without one the built-in emulated BIOS is used
_BIOS_FILES: Final[dict[str, str]] = {
    'us_eu': 'mpr-17933.bin',
    'japan': 'sega_101.bin',
}


_CONTROLLER_MAPPING: Final[dict[str, str]] = {
    'start': 'start',
    'select': 'select',
    'a': 'b',
    'b': 'a',
    'pageup': 'c',
    'x': 'y',
    'y': 'x',
    'pagedown': 'z',
    'up': 'up',
    'down': 'down',
    'left': 'left',
    'right': 'right',
    'l2': 'l',
    'r2': 'r',
    'joystick1up': 'analogy',
    'joystick1left': 'analogx',
}

_PAD_TYPES: Final[dict[str, str]] = {
    'auto': 'auto',
    '1': 'analog',
    '0': 'digital',
}

# RetroArch's Saturn cores have C and Z on the opposite shoulder buttons
_RETROARCH_MAPPING: Final[dict[str, str]] = {
    **_CONTROLLER_MAPPING,
    'pageup': 'z',
    'pagedown': 'c',
}


@cached_dataclass
class Tarvos(Emulator):
    needs_sdl_game_controller_config = True
    display_name = 'Tarvos'

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'tarvos',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        _CONFIG_DIR.mkdir(parents=True, exist_ok=True)

        # The emulator reads '<rom file name>.config', extension included
        config_file = _CONFIG_DIR / f'{self.rom.name}.config'
        ctrl_config_file = _CONFIG_DIR / 'keymapv2.json'

        config = None
        if config_file.exists():
            try:
                config = json.loads(config_file.read_text())
            except ValueError as e:
                keep_damaged_copy(config_file, e)

        if config is None:
            config = {
                'Aspect rate': 0,
                'Resolution': 0,
                'Rotate screen': False,
                'Rotate screen resolution': 0,
                'Use compute shader': False,
            }

        # Apply current system settings on top of whatever was loaded
        config['Aspect rate'] = self.config.get_int('yaba_aspect', 0)
        config['Resolution'] = self.config.get_int('yaba_resolution', 3)
        config['Rotate screen'] = False
        config['Rotate screen resolution'] = self.config.get_int('yaba_rbg_resolution', 0)
        config['Use compute shader'] = self.config.get_bool('yaba_shader', False)

        with config_file.open('w') as f:
            json.dump(config, f, indent=2)

        mapping = (
            _CONTROLLER_MAPPING
            if self.config.get_str('yaba_controller_layout', 'retroarch') == 'default'
            else _RETROARCH_MAPPING
        )

        # Configure the first two controllers
        data: dict[str, Any] = {}
        pad_args: list[str] = []
        for pad in self.controllers[:2]:
            ctrl_id = f'{pad.index}_{pad.real_name}_{pad.guid}'
            if ctrl_id not in data:
                data[ctrl_id] = {}

            player_index = int(pad.index) + 1
            # auto uses the analog pad for the games whose disc lists it
            pad_type = _PAD_TYPES.get(self.config.get_str(f'yaba_player{player_index}', 'auto'), 'auto')
            pad_args += [f'--pad{player_index}', pad_type]

            player_key = f'player{player_index}'
            data[player_key] = {
                'DeviceID': int(pad.index),
                'deviceGUID': pad.guid,
                'deviceName': pad.real_name,
                'padmode': int(pad_type == 'analog'),
            }

            for input_name, inp in pad.inputs.items():
                if input_name not in mapping:
                    continue

                data[ctrl_id][mapping[input_name]] = {
                    'id': int(inp.id),
                    'type': inp.type,
                    'value': int(inp.value),
                }

        with ctrl_config_file.open('w') as f:
            json.dump(data, f, indent=2)

        args: list[str | Path] = [_TARVOS_BIN, '-i', self.rom, *pad_args]

        # The emulator falls back to OpenGL without a Vulkan driver
        args += ['--renderer', self.config.get_str('yaba_renderer', 'opengl')]

        bios_file = _BIOS_FILES.get(self.config.get_str('yaba_bios', 'emulated'))
        if bios_file is not None and (BIOS / bios_file).exists():
            args += ['-b', BIOS / bios_file]

        # The emulator's own default is ntsc
        args += ['--video', self.config.get_str('yaba_video_format', 'auto')]

        if not self.config.get_bool('yaba_frameskip', True):
            args.append('-nf')

        scsp_sync = self.config.get_int('yaba_scsp_sync', 1)
        if scsp_sync > 1:
            args += ['-s', str(scsp_sync)]

        return Command(args)
