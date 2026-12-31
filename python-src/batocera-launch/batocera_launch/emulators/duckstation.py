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

import logging
import re
from io import StringIO
from os import environ
from pathlib import Path
from typing import TYPE_CHECKING, Final, Self

from batocera_common.configparser import CaseSensitiveConfigParser
from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import BIOS, CACHE, CHEATS, CONFIGS, ROMS, SAVES, SCREENSHOTS
from batocera_launch import BatoceraException, Command, Emulator, Gun, HotkeysContext, state_manager

if TYPE_CHECKING:
    from collections.abc import Mapping, Sequence

_logger: Final = logging.getLogger(__name__)

# DuckStation's state names, the folder they used to be in is shared with other emulators
_STATE_NAME: Final = re.compile(r'(savestate_\d+|.+_(\d+|resume))\.sav')

_LANGUAGES: Final = {
    'en_US': 'en',
    'da_DK': 'da',
    'de_DE': 'de',
    'fr_FR': 'fr',
    'es_ES': 'es-ES',
    'es_MX': 'es',
    'he_IL': 'he',
    'it_IT': 'it',
    'ja_JP': 'ja',
    'ko_KR': 'ko',
    'nb_NO': 'no',
    'nl_NL': 'nl',
    'pl_PL': 'pl',
    'pt_BR': 'pt-BR',
    'pt_PT': 'pt-PT',
    'ru_RU': 'ru',
    'sv_SE': 'sv',
    'tr_TR': 'tr',
    'uk_UA': 'uk',
    'vi_VN': 'vi',
    'zh_CN': 'zh-CN',
}

_BIOS_LISTS: Final[Mapping[str, Sequence[str]]] = {
    'NTSCU': ['scph101.bin', 'scph1001.bin', 'scph5501.bin', 'scph7001.bin', 'scph7501.bin'],
    'PAL': [
        'scph1002.bin',
        'scph5502.bin',
        'scph5552.bin',
        'scph7002.bin',
        'scph7502.bin',
        'scph9002.bin',
        'scph102a.bin',
        'scph102b.bin',
    ],
    'NTSCJ': [
        'scph100.bin',
        'scph1000.bin',
        'scph3000.bin',
        'scph3500.bin',
        'scph5500.bin',
        'scph7000.bin',
        'scph7003.bin',
    ],
    'Uni': ['psxonpsp660.bin', 'ps1_rom.bin'],
}

_BIOS_REGION_KEYS: Final = {'NTSCU': 'PathNTSCU', 'PAL': 'PathPAL', 'NTSCJ': 'PathNTSCJ'}

_PEDAL_KEYS: Final = {1: 'c', 2: 'v', 3: 'b', 4: 'n'}

_STATE_SLOTS: Final = range(1, 11)

# DuckStation sizes the rewind buffer in MB. A state takes up to about 7.6MB (System::GetRewindSlotSize),
# whatever the rendering resolution, so this always leaves room for the whole duration.
_REWIND_STATE_MB: Final = 8

# Menu value: (total seconds, seconds between states)
_REWIND: Final[Mapping[str, tuple[int, float]]] = {
    '5': (5, 0.05),
    '10': (10, 0.1),
    '15': (15, 1),
    '30': (30, 1),
    '60': (60, 1),
    '90': (90, 1),
    '120': (120, 1),
}

# SDL2 pad bindings are identical for every controller
_PAD_BINDINGS: Final = {
    'Up': 'DPadUp',
    'Right': 'DPadRight',
    'Down': 'DPadDown',
    'Left': 'DPadLeft',
    'Triangle': 'Y',
    'Circle': 'B',
    'Cross': 'A',
    'Square': 'X',
    'Select': 'Back',
    'Start': 'Start',
    'L1': 'LeftShoulder',
    'R1': 'RightShoulder',
    'L2': '+LeftTrigger',
    'R2': '+RightTrigger',
    'L3': 'LeftStick',
    'R3': 'RightStick',
    'LLeft': '-LeftX',
    'LRight': '+LeftX',
    'LDown': '+LeftY',
    'LUp': '-LeftY',
    'RLeft': '-RightX',
    'RRight': '+RightX',
    'RDown': '+RightY',
    'RUp': '-RightY',
    'SmallMotor': 'SmallMotor',
    'LargeMotor': 'LargeMotor',
}

_NEGCON_BINDINGS: Final = {
    'A': 'B',
    'B': 'Y',
    'I': '+RightTrigger',
    'II': '+LeftTrigger',
    'L': 'LeftShoulder',
    'R': 'RightShoulder',
    'SteeringLeft': '-LeftX',
    'SteeringRight': '+LeftX',
}

_HOTKEYS: Final = {
    'FastForward': 'Keyboard/Tab',
    'Reset': 'Keyboard/F6',
    'LoadSelectedSaveState': 'Keyboard/F1',
    'SaveSelectedSaveState': 'Keyboard/F2',
    'SelectPreviousSaveStateSlot': 'Keyboard/F3',
    'SelectNextSaveStateSlot': 'Keyboard/F4',
    'Screenshot': 'Keyboard/F10',
    'Rewind': 'Keyboard/F5',
    'OpenPauseMenu': 'Keyboard/F7',
    'ChangeDisc': 'Keyboard/F8',
}


def _language() -> str:
    return _LANGUAGES.get(environ['LANG'][:5], _LANGUAGES['en_US'])


def _rewrite_m3u_full_path(m3u: Path, /) -> Path:
    """Rewrite an m3u with absolute paths, working around DuckStation's handling of relative ones."""
    entries = [line.strip() for line in m3u.read_text().splitlines()]
    entries = [entry for entry in entries if entry and not entry.startswith('#')]
    if not entries:
        return m3u

    rewritten = Path('/tmp') / Path(entries[0]).with_suffix('.m3u').name
    with rewritten.open('w') as target:
        for entry in entries:
            disc = Path(entry)
            if not (disc.is_absolute() and disc.exists()):
                disc = m3u.parent / entry.removeprefix('/')
            target.write(f'{disc}\n')

    return rewritten


def _find_bios() -> dict[str, str]:
    try:
        files_lower = {file.name.lower(): file.name for file in BIOS.iterdir()}
    except OSError as e:
        raise BatoceraException(f'Unable to read BIOS directory: {BIOS}') from e

    found: dict[str, str] = {}

    for region, bios_list in _BIOS_LISTS.items():
        for bios in bios_list:
            if bios.lower() in files_lower:
                found[region] = files_lower[bios.lower()]
                break

    return found


def _migrate_saves() -> None:
    """Copy, once, what DuckStation saved in the psx folders before it read the folders from settings.ini."""
    new_saves = SAVES / 'duckstation'
    marker = new_saves / '.psx-migrated'
    if marker.exists():
        return

    old_saves = SAVES / 'psx'
    copies = [
        *((src, new_saves / 'memcards' / src.name) for src in old_saves.glob('*.mcd')),
        *((src, new_saves / src.name) for src in old_saves.glob('*.sav') if _STATE_NAME.fullmatch(src.name)),
        *((src, CHEATS / 'duckstation' / src.name) for src in (CHEATS / 'psx').glob('*.cht')),
    ]

    try:
        for src, dest in copies:
            if dest.exists() or not src.is_file():
                continue

            dest.parent.mkdir(parents=True, exist_ok=True)
            # a partial file must not pass for a migrated one
            partial = dest.with_name(f'{dest.name}.part')
            src.copy(partial, preserve_metadata=True)
            partial.replace(dest)
            _logger.info('copied %s to %s', src, dest)

        new_saves.mkdir(parents=True, exist_ok=True)
        marker.touch()
    except OSError:
        # tried again on the next launch
        _logger.exception('cannot copy the old DuckStation saves')


@cached_dataclass
class Duckstation(Emulator):
    needs_sdl_game_controller_config = True
    needs_sdl_controller_db = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'duckstation',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'menu': 'KEY_F7',
                'reset': 'KEY_F6',
                'previous_slot': 'KEY_F3',
                'next_slot': 'KEY_F4',
                'rewind': 'KEY_F5',
                'fastforward': 'KEY_TAB',
                'next_disk': 'KEY_F8',
            },
        }

    async def __aenter__(self) -> Self:
        # before anything starts the save state manager, or it takes the copies for new states
        _migrate_saves()
        return await super().__aenter__()

    @cached_property
    def sdl_controller_db_path(self) -> Path:
        return Path('/usr/bin/duckstation/resources/gamecontrollerdb.txt')

    def _write_settings(self) -> None:
        # DuckStation repeats a key that has several values, which a strict parser rejects
        settings = CaseSensitiveConfigParser(interpolation=None, strict=False)
        settings_path = self.config_dir / 'settings.ini'
        if settings_path.exists():
            settings.read_or_reset(settings_path)

        for section in (
            'Main',
            'ControllerPorts',
            'Console',
            'BIOS',
            'CPU',
            'GPU',
            'Display',
            'Audio',
            'GameList',
            'Cheevos',
            'TextureReplacements',
            'InputSources',
            'MemoryCards',
            'Folders',
            'Hotkeys',
            'CDROM',
        ):
            if not settings.has_section(section):
                settings.add_section(section)

        ## [Main]
        settings.set('Main', 'SettingsVersion', '3')  # Probably to be updated in the future
        settings.set('Main', 'InhibitScreensaver', 'true')
        settings.set('Main', 'StartPaused', 'false')
        settings.set('Main', 'StartFullscreen', 'true')
        settings.set('Main', 'PauseOnFocusLoss', 'false')
        settings.set('Main', 'ConfirmPowerOff', 'false')
        settings.set('Main', 'ApplyGameSettings', 'true')
        settings.set('Main', 'SetupWizardIncomplete', 'false')
        settings.set('Main', 'EmulationSpeed', self.config.get('duckstation_clocking', '1'))
        settings.set('Main', 'SyncToHostRefreshRate', self.config.get('duckstation_hrr', 'false'))

        # Rewind
        settings.remove_option('Main', 'RewindSaveSlots')
        if rewind := _REWIND.get(self.config.get_str('duckstation_rewind', 'false')):
            duration, frequency = rewind
            settings.set('Main', 'RewindEnable', 'true')
            settings.set('Main', 'RewindFrequency', f'{frequency:.6f}')  # Seconds between states
            settings.set('Main', 'RewindBufferSizeMB', str(round(duration / frequency) * _REWIND_STATE_MB))
        else:
            settings.set('Main', 'RewindEnable', 'false')

        settings.set('Main', 'EnableDiscordPresence', 'false')
        settings.set('Main', 'Language', _language())

        ## [ControllerPorts]
        settings.set('ControllerPorts', 'MultitapMode', 'Disabled')
        settings.set('ControllerPorts', 'PointerXScale', '8')
        settings.set('ControllerPorts', 'PointerYScale', '8')
        settings.set('ControllerPorts', 'PointerXInvert', 'false')
        settings.set('ControllerPorts', 'PointerYInvert', 'false')

        ## [Console]
        settings.set('Console', 'Region', self.config.get('duckstation_region', 'Auto'))

        ## [BIOS]
        settings.set('BIOS', 'SearchDirectory', str(BIOS))
        settings.set('BIOS', 'PatchFastBoot', self.config.get('duckstation_PatchFastBoot', 'false'))

        found_bios = _find_bios()

        if not found_bios:
            raise BatoceraException('No PSX1 BIOS found')

        if uni_bios := found_bios.get('Uni'):
            for key in _BIOS_REGION_KEYS.values():
                settings.set('BIOS', key, uni_bios)
        else:
            for region, bios in found_bios.items():
                settings.set('BIOS', _BIOS_REGION_KEYS[region], bios)

        ## [CPU]
        settings.set('CPU', 'ExecutionMode', self.config.get('duckstation_executionmode', 'Recompiler'))

        ## [GPU]
        settings.set('GPU', 'Renderer', self.config.get('duckstation_gfxbackend', 'Vulkan'))
        # Multisampling force (MSAA or SSAA) - no GUI option any more...
        settings.set('GPU', 'PerSampleShading', 'false')
        settings.set('GPU', 'Multisamples', '1')
        settings.set('GPU', 'ResolutionScale', self.config.get('duckstation_resolution_scale', '1'))
        settings.set('GPU', 'WidescreenHack', self.config.get('duckstation_widescreen_hack', 'false'))
        settings.set(
            'GPU', 'ForceVideoTiming', self.config.get_bool('duckstation_60hz', return_values=('NTSC', 'Disabled'))
        )
        # The names are case-sensitive; older menus saved Jinc2
        texture_filter = self.config.get_str('duckstation_texture_filtering', 'Nearest')
        settings.set('GPU', 'TextureFilter', texture_filter.replace('Jinc2', 'JINC2'))
        pgxp = self.config.get('duckstation_pgxp', 'true')
        settings.set('GPU', 'PGXPEnable', pgxp)
        settings.set('GPU', 'PGXPCulling', pgxp)
        settings.set('GPU', 'PGXPTextureCorrection', pgxp)
        # Automatic follows DuckStation's game database
        settings.set('GPU', 'PGXPPreserveProjFP', 'Automatic')
        settings.set('GPU', 'PGXPDepthBuffer', self.config.get('duckstation_pgxp_depth', 'false'))
        if self.config.get_bool('duckstation_truecolour'):
            dithering_mode = 'TrueColor'
        else:
            dithering_mode = self.config.get_bool('duckstation_dithering', True, return_values=('Scaled', 'Unscaled'))
        settings.set('GPU', 'DitheringMode', dithering_mode)
        settings.set(
            'GPU',
            'DeinterlacingMode',
            self.config.get_bool('duckstation_interlacing', return_values=('Progressive', 'Adaptive')),
        )

        if antialiasing := self.config.get_str('duckstation_antialiasing'):
            if 'ssaa' in antialiasing:
                settings.set('GPU', 'PerSampleShading', 'true')
                settings.set('GPU', 'Multisamples', antialiasing.split('-')[0])
            else:
                settings.set('GPU', 'Multisamples', antialiasing)
                settings.set('GPU', 'PerSampleShading', 'false')
        # Also draws everything on the CPU, can be turned off in batocera.conf on slow boards
        settings.set(
            'GPU', 'UseSoftwareRendererForReadbacks', self.config.get('duckstation_software_readbacks', 'true')
        )

        ## [Display]
        aspect_ratio = self.config.get_str('duckstation_ratio')
        stretch = self.config.get('duckstation_stretch', 'false')
        if stretch == 'true' or aspect_ratio == 'Auto (Match Window)':
            settings.set('Display', 'AspectRatio', 'Stretch To Fill')
        else:
            settings.set('Display', 'AspectRatio', aspect_ratio or 'Auto (Game Native)')

        if aspect_ratio is not None and aspect_ratio != '4:3':
            self.config['bezel'] = 'none'

        settings.set('Display', 'VSync', self.config.get('duckstation_vsync', 'false'))
        settings.set('Display', 'CropMode', self.config.get('duckstation_CropMode', 'Overscan'))
        settings.set('Display', 'ShowOSDMessages', self.config.get('duckstation_osd', 'false'))
        integer = self.config.get_str('duckstation_integer')
        linear = self.config.get_str('duckstation_linear')
        settings.set('Display', 'OptimalFramePacing', self.config.get('duckstation_ofp', 'false'))
        if integer is None and linear is None:
            settings.remove_option('Display', 'Scaling')
        elif integer == 'true':
            settings.set('Display', 'Scaling', 'NearestInteger' if linear == 'false' else 'BilinearInteger')
        else:
            settings.set('Display', 'Scaling', 'Nearest' if linear == 'false' else 'BilinearSmooth')

        if stretch == 'true' and integer != 'true':
            self.config['bezel'] = 'none'

        ## [Audio]
        settings.set('Audio', 'Backend', 'SDL')
        settings.set('Audio', 'StretchMode', self.config.get('duckstation_audio_mode', 'TimeStretch'))

        ## [GameList]
        settings.set('GameList', 'RecursivePaths', str(ROMS / 'psx'))

        ## [Cheevos]
        if self.config.get_bool('retroachievements'):
            settings.set('Cheevos', 'Enabled', 'true')
            settings.set('Cheevos', 'Username', self.config.get('retroachievements.username', ''))
            # Plain token, 008-plain-token.patch lets DuckStation accept it
            settings.set('Cheevos', 'Token', self.config.get('retroachievements.token', ''))
            # For "hardcore" retroachievement points (no save, no rewind...)
            settings.set(
                'Cheevos',
                'ChallengeMode',
                self.config.get_bool('retroachievements.hardcore', return_values=('true', 'false')),
            )
        else:
            settings.set('Cheevos', 'Enabled', 'false')

        ## [TextureReplacements]
        # Texture replacements live in system/configs/duckstation/textures/<psx game id>, Normal by default
        custom_textures = self.config.get_str('duckstation_custom_textures', 'normal')
        enable_replacements = 'false' if custom_textures in ('false', '0') else 'true'

        # Replacements need the texture cache, which only costs time without them
        settings.set('GPU', 'EnableTextureCache', enable_replacements)
        settings.set('TextureReplacements', 'EnableTextureReplacements', enable_replacements)
        settings.set('TextureReplacements', 'EnableVRAMWriteReplacements', enable_replacements)
        settings.set('TextureReplacements', 'PreloadTextures', 'true' if custom_textures == 'preload' else 'false')

        ## [InputSources]
        settings.set('InputSources', 'SDL', 'true')
        settings.set('InputSources', 'SDLControllerEnhancedMode', 'false')
        settings.set('InputSources', 'XInput', 'false')
        settings.set('InputSources', 'RawInput', 'true' if self.config.use_guns and self.guns else 'false')

        ## [MemoryCards]
        settings.set('MemoryCards', 'Directory', str(SAVES / 'duckstation' / 'memcards'))

        ## [Folders]
        for directory in (CACHE / 'duckstation', SCREENSHOTS, SAVES / 'duckstation', CHEATS / 'duckstation'):
            directory.mkdir(parents=True, exist_ok=True)

        settings.set('Folders', 'Cache', str(CACHE / 'duckstation'))
        settings.set('Folders', 'Screenshots', str(SCREENSHOTS))
        settings.set('Folders', 'SaveStates', str(SAVES / 'duckstation'))
        settings.set('Folders', 'Cheats', str(CHEATS / 'duckstation'))

        self._write_pads(settings)
        self._write_guns(settings)

        ## [Hotkeys]
        # Force defaults to be aligned with evmapy
        for hotkey, key in _HOTKEYS.items():
            settings.set('Hotkeys', hotkey, key)
        if settings.has_option('Hotkeys', 'OpenQuickMenu'):
            settings.remove_option('Hotkeys', 'OpenQuickMenu')
        # the save state manager's keys for each slot; DuckStation's per-game slots are the *GlobalState* names
        for slot in _STATE_SLOTS:
            settings.remove_option('Hotkeys', f'LoadGameState{slot}')
            settings.remove_option('Hotkeys', f'SaveGameState{slot}')
            settings.set('Hotkeys', f'LoadGlobalState{slot}', f'Keyboard/Control & Keyboard/F{slot}')
            settings.set('Hotkeys', f'SaveGlobalState{slot}', f'Keyboard/Control & Keyboard/Shift & Keyboard/F{slot}')

        ## [CDROM]
        settings.set('CDROM', 'AllowBootingWithoutSBIFile', self.config.get('duckstation_boot_without_sbi', 'false'))

        ## [UI]
        if not settings.has_section('UI'):
            settings.add_section('UI')
            settings.set('UI', 'UnofficialBuildWarningConfirmed', 'true')

        settings_path.parent.mkdir(parents=True, exist_ok=True)
        content = StringIO()
        settings.write(content)
        settings_path.write_text(content.getvalue().replace('\n\t', '\n'))

    def _write_pads(self, settings: CaseSensitiveConfigParser, /) -> None:
        for player in range(1, 9):
            section = f'Pad{player}'
            if settings.has_section(section):
                settings.remove_section(section)
            settings.add_section(section)
            settings.set(section, 'Type', 'None')

        settings.set('ControllerPorts', 'MultitapMode', 'Disabled')

        for player, pad in enumerate(self.controllers[:8], start=1):
            # automatically add the multi-tap
            if player > 2:
                settings.set('ControllerPorts', 'MultitapMode', 'BothPorts' if player > 4 else 'Port1Only')

            section = f'Pad{player}'
            sdl = f'SDL-{pad.index}'
            controller_type = self.config.get_str(f'duckstation_Controller{player}')

            settings.set(section, 'Type', controller_type or 'DigitalController')

            for option, binding in _PAD_BINDINGS.items():
                settings.set(section, option, f'{sdl}/{binding}')

            # D-Pad to Joystick
            digitalmode = self.config.get_bool('duckstation_digitalmode')
            settings.set(section, 'AnalogDPadInDigitalMode', 'true' if digitalmode else 'false')
            if digitalmode and controller_type == 'AnalogController':
                # toggle analog mode on Guide alone
                settings.set(section, 'Analog', f'{sdl}/Guide')

            if controller_type in ('NeGcon', 'NeGconRumble'):
                for option, binding in _NEGCON_BINDINGS.items():
                    settings.set(section, option, f'{sdl}/{binding}')

            if controller_type == 'PlayStationMouse':
                settings.set(section, 'Right', f'{sdl}/B')
                settings.set(section, 'Left', f'{sdl}/A')

    def _write_guns(self, settings: CaseSensitiveConfigParser, /) -> None:
        if not (self.config.use_guns and self.guns):
            return

        for player, _ in enumerate(self.guns[:8], start=1):
            section = f'Pad{player}'
            pointer = f'Pointer-{player - 1}'
            settings.set(section, 'Pointer', pointer)
            settings.set(section, 'Trigger', f'{pointer}/LeftButton')
            # Justifier ROM mapping: BTN_LEFT = Trigger | BTN_RIGHT = Back | BTN_MIDDLE = Start
            if self.metadata.get('gun_type') == 'justifier':
                settings.set(section, 'Type', 'Justifier')
                settings.set(section, 'Back', f'{pointer}/RightButton')
                settings.set(section, 'Start', f'{pointer}/MiddleButton')
            else:
                # GunCon ROM mapping: BTN_LEFT = Trigger | BTN_RIGHT = A | BTN_MIDDLE = B
                settings.set(section, 'Type', 'GunCon')
                settings.set(section, 'B', f'{pointer}/MiddleButton')
                # Button A is the right button or the pedal key. DuckStation reads a repeated key as one more
                # binding of the same input; configparser can't write a key twice, hence the newline
                button_a = f'{pointer}/RightButton'
                pedal_key = self.config.get_str(f'controllers.pedals{player}', _PEDAL_KEYS.get(player))
                if pedal_key:
                    button_a += f'\nA = Keyboard/{pedal_key.upper()}'
                settings.set(section, 'A', button_a)

            # Crosshairs - RGB colour code. Player 1 red; the others blue.
            settings.set(section, 'CrosshairScale', self.config.get('duckstation_crosshair', '0'))
            settings.set(section, 'CrosshairColor', 'FF0000' if player == 1 else '0000FF')

    async def configure(self) -> Command:
        rom = _rewrite_m3u_full_path(self.rom) if self.rom.suffix == '.m3u' else self.rom

        self._write_settings()

        args: list[str | Path] = [
            '/usr/bin/duckstation/duckstation-qt',
            '-batch',
            '-nogui',
            *state_manager(self.config).boot_args,
            '--',
            rom,
        ]

        env: dict[str, str | Path] = {
            'XDG_CONFIG_HOME': CONFIGS,
            'SDL_JOYSTICK_HIDAPI': '0',
            **dict(Gun.get_envs_for_lightguns_sorting(self.guns)),
        }

        return Command(args, env=env)
