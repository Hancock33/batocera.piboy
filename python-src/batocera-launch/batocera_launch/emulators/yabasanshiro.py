from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import BIOS, CONFIGS
from batocera_launch import Command, Emulator, HotkeysContext

_YABASANSHIRO_BIN: Final = Path('/usr/bin/yabasanshiro/yabasanshiro')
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


@cached_dataclass
class Yabasanshiro(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'yabasanshiro',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    async def configure(self) -> Command:
        _CONFIG_DIR.mkdir(parents=True, exist_ok=True)

        # The emulator reads '<rom file name>.config', extension included
        config_file = _CONFIG_DIR / f'{self.rom.name}.config'
        ctrl_config_file = _CONFIG_DIR / 'keymapv2.json'

        if config_file.exists():
            with config_file.open() as f:
                config = json.load(f)
        else:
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

        # Configure the first two controllers
        data: dict[str, Any] = {}
        for pad in self.controllers[:2]:
            ctrl_id = f'{pad.index}_{pad.real_name}_{pad.guid}'
            if ctrl_id not in data:
                data[ctrl_id] = {}

            player_index = int(pad.index) + 1
            pad_mode = self.config.get_int(f'yaba_player{player_index}', 0)

            player_key = f'player{player_index}'
            data[player_key] = {
                'DeviceID': int(pad.index),
                'deviceGUID': pad.guid,
                'deviceName': pad.real_name,
                'padmode': pad_mode,
            }

            for input_name, inp in pad.inputs.items():
                if input_name not in _CONTROLLER_MAPPING:
                    continue

                if input_name == 'joystick1left':
                    data[ctrl_id]['analogleft'] = {'id': 4, 'type': 'axis', 'value': 0}
                    data[ctrl_id]['analogright'] = {'id': 5, 'type': 'axis', 'value': 0}

                data[ctrl_id][_CONTROLLER_MAPPING[input_name]] = {
                    'id': int(inp.id),
                    'type': inp.type,
                    'value': int(inp.value),
                }

        with ctrl_config_file.open('w') as f:
            json.dump(data, f, indent=2)

        args: list[str | Path] = [_YABASANSHIRO_BIN, '-i', self.rom]

        # OpenGL is the emulator's default, and its fallback without a Vulkan driver
        if self.config.get_str('yaba_renderer', 'vulkan') == 'opengl':
            args += ['--renderer', 'opengl']

        bios_file = _BIOS_FILES.get(self.config.get_str('yaba_bios', 'emulated'))
        if bios_file is not None and (BIOS / bios_file).exists():
            args += ['-b', BIOS / bios_file]

        if not self.config.get_bool('yaba_frameskip', True):
            args.append('-nf')

        scsp_sync = self.config.get_int('yaba_scsp_sync', 1)
        if scsp_sync > 1:
            args += ['-s', str(scsp_sync)]

        return Command(args)
