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

# Loading screen of batocera-launch, see loading.py
# Looks like a Commodore 64 loading a game, with the raster bars of the turbo loaders in the border
# usage: batocera-loading <status file> <title> <system> <logo> <background>

from __future__ import annotations

import os
import random
import sys
import time
import unicodedata
from pathlib import Path
from typing import Final

os.environ.setdefault('PYGAME_HIDE_SUPPORT_PROMPT', '1')

import pygame

# The palette of the C64, without the greys
_BLACK: Final = (0, 0, 0)
_WHITE: Final = (255, 255, 255)
_RED: Final = (136, 57, 50)
_CYAN: Final = (103, 182, 189)
_PURPLE: Final = (139, 63, 150)
_GREEN: Final = (85, 160, 73)
_BLUE: Final = (64, 49, 141)
_YELLOW: Final = (191, 206, 114)
_ORANGE: Final = (139, 84, 41)
_LIGHT_RED: Final = (184, 105, 98)
_LIGHT_GREEN: Final = (148, 224, 137)
_LIGHT_BLUE: Final = (120, 105, 196)

# without the blue of the text screen, which would blur its edge
_BARS: Final = (
    _BLACK,
    _WHITE,
    _RED,
    _CYAN,
    _PURPLE,
    _GREEN,
    _YELLOW,
    _ORANGE,
    _LIGHT_RED,
    _LIGHT_GREEN,
    _LIGHT_BLUE,
)

# The text screen, smaller when the display is too narrow for it
_COLUMNS: Final = 40
_ROWS: Final = 25
_CELL: Final = 8
# Rows at the bottom of the text screen for the logo of the game
_LOGO_ROWS: Final = 8

# 8x8 characters, one byte per line from the top, the high bit is on the left
_GLYPHS: Final = {
    ' ': 0x0000000000000000,
    '!': 0x1818181800001800,
    '"': 0x6666660000000000,
    '#': 0x6666FF66FF666600,
    '$': 0x183E603C067C1800,
    '%': 0x62660C1830664600,
    '&': 0x3C663C3867663F00,
    "'": 0x060C180000000000,
    '(': 0x0C18303030180C00,
    ')': 0x30180C0C0C183000,
    '*': 0x00663CFF3C660000,
    '+': 0x0018187E18180000,
    ',': 0x0000000000181830,
    '-': 0x0000007E00000000,
    '.': 0x0000000000181800,
    '/': 0x0003060C18306000,
    '0': 0x3C666E7666663C00,
    '1': 0x1818381818187E00,
    '2': 0x3C66060C30607E00,
    '3': 0x3C66061C06663C00,
    '4': 0x060E1E667F060600,
    '5': 0x7E607C0606663C00,
    '6': 0x3C66607C66663C00,
    '7': 0x7E660C1818181800,
    '8': 0x3C66663C66663C00,
    '9': 0x3C66663E06663C00,
    ':': 0x0000180000180000,
    ';': 0x0000180000181830,
    '<': 0x0E18306030180E00,
    '=': 0x00007E007E000000,
    '>': 0x70180C060C187000,
    '?': 0x3C66060C18001800,
    '@': 0x3C666E6E60623C00,
    'A': 0x183C667E66666600,
    'B': 0x7C66667C66667C00,
    'C': 0x3C66606060663C00,
    'D': 0x786C6666666C7800,
    'E': 0x7E60607860607E00,
    'F': 0x7E60607860606000,
    'G': 0x3C66606E66663C00,
    'H': 0x6666667E66666600,
    'I': 0x3C18181818183C00,
    'J': 0x1E0C0C0C0C6C3800,
    'K': 0x666C7870786C6600,
    'L': 0x6060606060607E00,
    'M': 0x63777F6B63636300,
    'N': 0x66767E7E6E666600,
    'O': 0x3C66666666663C00,
    'P': 0x7C66667C60606000,
    'Q': 0x3C666666663C0E00,
    'R': 0x7C66667C786C6600,
    'S': 0x3C66603C06663C00,
    'T': 0x7E18181818181800,
    'U': 0x6666666666663C00,
    'V': 0x66666666663C1800,
    'W': 0x6363636B7F776300,
    'X': 0x66663C183C666600,
    'Y': 0x6666663C18181800,
    'Z': 0x7E060C1830607E00,
    '[': 0x3C30303030303C00,
    ']': 0x3C0C0C0C0C0C3C00,
    '_': 0x00000000000000FF,
}

_PUNCTUATION: Final = str.maketrans({
    '\u2018': "'",
    '\u2019': "'",
    '\u201c': '"',
    '\u201d': '"',
    '\u2013': '-',
    '\u2014': '-',
})

# For what is not in _GLYPHS, the default font of pygame has no Asian characters
_FONTS: Final = 'nanumgothic,notosanscjkjp,notosansjp,dejavusans'

# Seconds the screen stays once the emulator is started, unless its window shows up before
_LAUNCH_TIMEOUT: Final = 10

_FPS: Final = 20
# The border moves slower than that, to leave the CPU to the emulator on small boards
_BORDER_FPS: Final = 10


def read_status(path: Path, /) -> tuple[str, str] | None:
    """Return the state and the text, or None once the launcher is done."""
    try:
        lines = path.read_text(encoding='utf-8', errors='replace').splitlines()
    except OSError:
        return None

    return (lines[0], lines[1]) if len(lines) > 1 else None


def to_c64(text: str, /) -> str:
    """Upper case without accents, characters that have no glyph are kept."""
    result = ''
    for char in text.translate(_PUNCTUATION).upper():
        plain = ''.join(c for c in unicodedata.normalize('NFKD', char) if not unicodedata.combining(c))
        result += plain if plain and all(c in _GLYPHS for c in plain) else char
    return result


def cells(char: str, /) -> int:
    return 2 if unicodedata.east_asian_width(char) in {'W', 'F'} else 1


def wrap(text: str, columns: int, /) -> list[str]:
    """Break anywhere, as the C64 does."""
    lines = ['']
    used = 0
    for char in text:
        if used + cells(char) > columns:
            lines.append('')
            used = 0
        lines[-1] += char
        used += cells(char)
    return lines


def fit_text(text: str, columns: int, /) -> str:
    if sum(map(cells, text)) <= columns:
        return text
    return f'{wrap(text, columns - 3)[0]}...'


def load_image(path: str, /) -> pygame.Surface | None:
    if not path:
        return None
    try:
        return pygame.image.load(path)
    except pygame.error, OSError:
        return None


class Screen:
    def __init__(self, title: str, system: str, logo: str, /) -> None:
        self.title = to_c64(title).replace('"', "'")
        self.system = to_c64(system)
        self.logo = load_image(logo)
        self.steps: list[str] = []
        self.resize(pygame.display.get_desktop_sizes()[0])

    def resize(self, size: tuple[int, int], /) -> None:
        self.size = size
        self.surface = pygame.display.set_mode(size)
        width, height = size
        # size of a C64 pixel, whole so that they are all the same. The short side is for portrait screens
        self.scale = max(1, round(min(width, height) / 240))
        self.cell = _CELL * self.scale
        # at least two cells of border on each side
        self.columns = max(8, min(_COLUMNS, width // self.cell - 4))
        self.rows = max(8, min(_ROWS, height // self.cell - 4))

        self.area = pygame.Rect(0, 0, self.columns * self.cell, self.rows * self.cell)
        self.area.center = (width // 2, height // 2)
        self.cursor = pygame.Rect(self.area.topleft, (self.cell, self.cell))
        self.border = [
            pygame.Rect(0, 0, width, self.area.top),
            pygame.Rect(0, self.area.bottom, width, height - self.area.bottom),
            pygame.Rect(0, self.area.top, self.area.left, self.area.height),
            pygame.Rect(self.area.right, self.area.top, width - self.area.right, self.area.height),
        ]
        self.glyphs: dict[str, pygame.Surface] = {}
        self.font: pygame.font.Font | None = None
        self.bars, self.bars_period = self._make_bars()
        self.frame = -1

    def draw(self, state: str, text: str, /) -> None:
        step = to_c64(text)
        if not self.steps or self.steps[-1] != step:
            self.steps.append(step)

        self.surface.fill(_BLUE, self.area)

        lines = [
            '',
            self._centre(self._first_fit(f'**** {self.system} ****', self.system)),
            '',
            self._centre(
                self._first_fit('64K RAM SYSTEM  38911 BASIC BYTES FREE', '64K RAM SYSTEM  38911 FREE', '38911 FREE')
            ),
            '',
            'READY.',
            *wrap(f'LOAD"{self.title}",8,1', self.columns),
            '',
            fit_text(f'SEARCHING FOR {self.title}', self.columns),
            'LOADING',
        ]
        for step in self.steps:
            lines += wrap(step, self.columns)
        if state == 'launch':
            lines += ['READY.', 'RUN']

        # the last row is for the cursor, the text scrolls once it is full
        rows = self.rows - 1
        if self.logo is not None and rows > _LOGO_ROWS * 2:
            rows -= _LOGO_ROWS
            self._draw_logo(self.logo)
        lines = lines[-rows:]

        for row, line in enumerate(lines):
            self._draw_line(line, row)
        self.cursor.topleft = (self.area.left, self.area.top + len(lines) * self.cell)

        self.frame = -1
        self.animate(0)
        pygame.display.flip()

    def animate(self, elapsed: float, /) -> None:
        # only the border and the cursor move, a full redraw would take CPU time from the emulator on small boards
        frame = int(elapsed * _BORDER_FPS)
        if frame == self.frame:
            return
        self.frame = frame

        # the bars roll instead of changing at random, which would flash
        offset = frame * 2 * self.scale % self.bars_period
        for rect in self.border:
            self.surface.blit(self.bars, rect, rect.move(0, offset))

        self.surface.fill(_BLUE if frame // 4 % 2 else _LIGHT_BLUE, self.cursor)
        pygame.display.update([*self.border, self.cursor])

    def _make_bars(self) -> tuple[pygame.Surface, int]:
        """Return the bars, and the height after which they repeat."""
        width, height = self.size
        # always the same bars, a redraw must not change them
        rng = random.Random(64)
        bars: list[tuple[int, tuple[int, int, int]]] = []
        for _ in range(4):
            bars += [(rng.randint(3, 12) * self.scale, colour) for colour in rng.sample(_BARS, len(_BARS))]
        period = sum(size for size, _ in bars)

        surface = pygame.Surface((width, height + period)).convert()
        top = 0
        while top < height + period:
            for size, colour in bars:
                surface.fill(colour, (0, top, width, size))
                top += size
        return surface, period

    def _first_fit(self, *texts: str) -> str:
        return next((text for text in texts if fit_text(text, self.columns) == text), fit_text(texts[-1], self.columns))

    def _centre(self, text: str, /) -> str:
        return ' ' * ((self.columns - sum(map(cells, text))) // 2) + text

    def _draw_line(self, text: str, row: int, /) -> None:
        x, y = self.area.left, self.area.top + row * self.cell
        for char in text:
            glyph = self.glyphs.get(char)
            if glyph is None:
                glyph = self.glyphs[char] = self._make_glyph(char)
            self.surface.blit(glyph, (x, y))
            x += cells(char) * self.cell

    def _make_glyph(self, char: str, /) -> pygame.Surface:
        glyph = pygame.Surface((cells(char) * self.cell, self.cell))
        glyph.fill(_BLUE)

        if (bits := _GLYPHS.get(char)) is not None:
            for index in range(_CELL * _CELL):
                if bits >> (_CELL * _CELL - 1 - index) & 1:
                    y, x = divmod(index, _CELL)
                    glyph.fill(_LIGHT_BLUE, (x * self.scale, y * self.scale, self.scale, self.scale))
            return glyph

        # looking up the system fonts is slow, most titles don't need them
        if self.font is None:
            self.font = pygame.font.SysFont(_FONTS, self.cell)
        try:
            image = self.font.render(char, True, _LIGHT_BLUE)
        except pygame.error:
            return glyph
        if image.get_width() > 0:
            fitted = image.get_rect().fit(glyph.get_rect())
            glyph.blit(pygame.transform.smoothscale(image.convert_alpha(), fitted.size), fitted)
        return glyph

    def _draw_logo(self, logo: pygame.Surface, /) -> None:
        # one cell of margin around it
        area = pygame.Rect(0, 0, self.columns - 2, _LOGO_ROWS - 2)
        fitted = logo.get_rect().fit(pygame.Rect(0, 0, area.width * _CELL, area.height * _CELL))
        # shrunk to the pixels of the C64, then enlarged without smoothing
        size = (max(1, fitted.width), max(1, fitted.height))
        image = pygame.transform.smoothscale(logo.convert_alpha(), size)
        image = pygame.transform.scale(image, (size[0] * self.scale, size[1] * self.scale))
        centre = (self.area.centerx, self.area.bottom - _LOGO_ROWS * self.cell // 2)
        self.surface.blit(image, image.get_rect(center=centre))


def main() -> None:
    # the background of the theme is not used, a C64 has none
    status_path, title, system, logo = sys.argv[1:5]
    path = Path(status_path)
    parent = os.getppid()

    # no pygame.init(), it would also open the audio and the gamepads
    pygame.display.init()
    pygame.font.init()

    # the emulator may have been started while pygame was loading, don't cover it
    status = read_status(path)
    if status is None or status[0] == 'launch':
        return

    screen = Screen(title, system, logo)
    pygame.display.set_caption('Loading')
    pygame.mouse.set_visible(False)

    clock = pygame.time.Clock()
    start = time.monotonic()
    launched: float | None = None
    had_focus = False
    drawn: tuple[str, str] | None = None

    # the parent changes when batocera-launch is gone
    while os.getppid() == parent and (status := read_status(path)) is not None:
        state, text = status
        now = time.monotonic()

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                return
            if event.type in {pygame.WINDOWEXPOSED, pygame.WINDOWSIZECHANGED}:
                drawn = None

        focused = pygame.key.get_focused()
        had_focus = had_focus or focused

        if state == 'launch':
            launched = launched or now
            # the window of the emulator took the focus
            if (had_focus and not focused) or now - launched > _LAUNCH_TIMEOUT:
                return

        # the launcher can change the video mode
        if (size := pygame.display.get_desktop_sizes()[0]) != screen.size:
            screen.resize(size)
            drawn = None

        if status != drawn:
            screen.draw(state, text)
            drawn = status

        screen.animate(now - start)
        clock.tick(_FPS)


if __name__ == '__main__':
    main()
