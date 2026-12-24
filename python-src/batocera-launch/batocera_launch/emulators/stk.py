from __future__ import annotations

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_common.paths import ROMS
from batocera_launch import Command, Emulator, HotkeysContext

_CONFIG_DIR: Final = Path('/userdata/system/.config/supertuxkart/config-0.10')
_DATA: Final = ROMS / 'ports' / 'stk'

# A ready-made player, so the game does not ask for a name or show the story intro on first start.
# The game adds the challenges, achievements and icon itself.
_PLAYERS_XML: Final = """\
<?xml version="1.0"?>
<players version="1">
    <current player="batocera"/>
    <player name="batocera" guest="false" use-frequency="1" unique-id="1"
            saved-session="false" saved-user="0" saved-token=""
            last-online-name="" last-was-online="false"
            remember-password="false" default-kart-color="0">
        <story-mode first-time="false" finished="false" speedrun-finished="false" story-ms="0" speedrun-ms="0"/>
        <achievements/>
    </player>
</players>
"""


@cached_dataclass
class Stk(Emulator):
    needs_sdl_game_controller_config = True

    @staticmethod
    def _ensure_config() -> None:
        _CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        players = _CONFIG_DIR / 'players.xml'
        if not players.exists():
            players.write_text(_PLAYERS_XML, encoding='utf-8')

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
        return {
            'name': 'supertuxkart',
            'keys': {'exit': ['KEY_LEFTALT', 'KEY_F4']},
        }

    @cached_property
    def in_game_ratio(self) -> float:
        return 16 / 9

    async def configure(self) -> Command:
        self._ensure_config()

        renderer = self.config.get_str('stk_renderer', 'vulkan')

        return Command(
            ['supertuxkart', f'--render-driver={renderer}', '-f'],
            env={'SUPERTUXKART_DATADIR': _DATA},
        )
