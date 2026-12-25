from __future__ import annotations

import shutil
from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

_CLAW_SRC: Final = Path('/usr/share/game_assets/openclaw')
_CLAWZIP_SRC: Final = Path('/usr/share/game_assets/openclaw_zip')
_CLAW_DST: Final = ROMS / 'ports' / 'openclaw'

# The game keeps its saves beside config.xml, so both stay in the rom folder
_CONFIG_XML: Final = """\
<Configuration>
  <Display>
    <Size width="640" height="480" />
    <Scale>1</Scale>
    <UseVerticalSync>true</UseVerticalSync>
    <IsFullscreen>true</IsFullscreen>
    <IsFullscreenDesktop>true</IsFullscreenDesktop>
  </Display>
  <Audio>
    <Frequency>44100</Frequency>
    <SoundChannels>1</SoundChannels>
    <MixingChannels>64</MixingChannels>
    <ChunkSize>2048</ChunkSize>
    <SoundVolume>50</SoundVolume>
    <MusicVolume>7</MusicVolume>
    <SoundOn>true</SoundOn>
    <MusicOn>true</MusicOn>
    <MusicRpcServerPath>MidiProc.exe</MusicRpcServerPath>
  </Audio>
  <Font>
    <Fontt>clacon.ttf</Fontt>
    <ConsoleFont font="clacon.ttf" size="20" />
  </Font>
  <Assets>
    <AssetsFolder></AssetsFolder>
    <RezArchive>CLAW.REZ</RezArchive>
    <CustomArchive>ASSETS.ZIP</CustomArchive>
    <ResourceCacheSize>150</ResourceCacheSize>
    <TempDir></TempDir>
    <SavesFile>SAVES.XML</SavesFile>
  </Assets>
  <Console>
    <BackgroundImagePath>console02.tga</BackgroundImagePath>
    <StretchBackgroundImage>
    </StretchBackgroundImage>
    <WidthRatio>1.0</WidthRatio>
    <HeightRatio>0.5</HeightRatio>
    <LineSeparatorHeight>3</LineSeparatorHeight>
    <CommandPromptOffsetY>10</CommandPromptOffsetY>
    <ConsoleAnimationSpeed>0.7</ConsoleAnimationSpeed>
    <FontPath>clacon.ttf</FontPath>
    <FontColor r="255" g="255" b="255" />
    <FontHeight>20</FontHeight>
    <LeftOffset>5</LeftOffset>
    <CommandPrompt>&gt; </CommandPrompt>
  </Console>
  <GlobalOptions>
    <MaxJumpSpeed>8.8</MaxJumpSpeed>
    <MaxFallSpeed>14.0</MaxFallSpeed>
    <IdleSoundQuoteInterval>15000</IdleSoundQuoteInterval>
    <PlatformSpeedModifier>0.015</PlatformSpeedModifier>
    <MaxJumpHeight>155</MaxJumpHeight>
    <PowerupMaxJumpHeight>205</PowerupMaxJumpHeight>
    <StartLookUpOrDownTime>1500</StartLookUpOrDownTime>
    <FreezeTime>2000</FreezeTime>
    <MaxLookUpOrDownDistance>250</MaxLookUpOrDownDistance>
    <LookUpOrDownSpeed>250</LookUpOrDownSpeed>
    <ClawRunningSpeed>4.5</ClawRunningSpeed>
    <SpringBoardSpringHeight>UNUSED</SpringBoardSpringHeight>
    <SpringBoardSpringSpeed>11</SpringBoardSpringSpeed>
    <ClawMinFallHeight>500</ClawMinFallHeight>
    <LoadAllLevelSaves>false</LoadAllLevelSaves>
    <ShowFps>false</ShowFps>
    <ShowPosition>false</ShowPosition>
  </GlobalOptions>
  <ControlOptions>
    <UseAlternateControls>false</UseAlternateControls>
    <TouchScreen>
      <Enable>false</Enable>
      <!-- Distance to make a decision (separate tap/press and move events) -->
      <!-- Range value 0..1 where 1 is screen width/height -->
      <DistanceThreshold>0.05</DistanceThreshold>
      <!-- How long make a decision in ms (separate short tap and long press) -->
      <TimeThreshold>100</TimeThreshold>
    </TouchScreen>
  </ControlOptions>
  <DebugOptions>
    <SkipMenu>false</SkipMenu>
    <SkipMenuToLevel>13</SkipMenuToLevel>
    <LastImplementedLevel>13</LastImplementedLevel>
    <SkipBossFightIntro>false</SkipBossFightIntro>
    <CpuDelay>0</CpuDelay>
  </DebugOptions>
</Configuration>
"""

# The default used to have no music, and to show the frame rate and the position
_SILENT_CONFIG_XML: Final = (
    _CONFIG_XML.replace('<MusicOn>true</MusicOn>', '<MusicOn>false</MusicOn>')
    .replace('<ShowFps>false</ShowFps>', '<ShowFps>true</ShowFps>')
    .replace('<ShowPosition>false</ShowPosition>', '<ShowPosition>true</ShowPosition>')
)

# Before that it also unlocked every level, which stops the game from saving
_UNLOCKED_CONFIG_XML: Final = _SILENT_CONFIG_XML.replace(
    '<LoadAllLevelSaves>false</LoadAllLevelSaves>', '<LoadAllLevelSaves>true</LoadAllLevelSaves>'
)

# An untouched one of these is replaced, a customised file is left alone
_OLD_CONFIGS: Final = (_SILENT_CONFIG_XML.strip(), _UNLOCKED_CONFIG_XML.strip())


@cached_dataclass
class Openclaw(Emulator):
    needs_sdl_game_controller_config = True

    @staticmethod
    def _ensure_config() -> None:
        _CLAW_DST.mkdir(parents=True, exist_ok=True)
        # SAVES.XML holds the player's progress, never replace it
        shutil.copytree(_CLAW_SRC, _CLAW_DST, dirs_exist_ok=True, ignore=shutil.ignore_patterns('SAVES.XML'))
        shutil.copytree(_CLAWZIP_SRC, _CLAW_DST, dirs_exist_ok=True)

        saves = _CLAW_DST / 'SAVES.XML'
        if not saves.exists():
            shutil.copy(_CLAW_SRC / 'SAVES.XML', saves)

        config = _CLAW_DST / 'config.xml'
        if not config.exists() or config.read_text(encoding='utf-8').strip() in _OLD_CONFIGS:
            config.write_text(_CONFIG_XML, encoding='utf-8')

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'openclaw',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @property
    def execution_path(self) -> Path | None:
        return self.rom.parent

    async def configure(self) -> Command:
        self._ensure_config()

        return Command(
            ['openclaw'],
            env={'SDL_AUTO_UPDATE_JOYSTICKS': '0'},
        )
