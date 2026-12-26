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
# usage: batocera-loading <status file> <title> <system> <logo> <background>

from __future__ import annotations

import os
import sys
import time
from pathlib import Path
from typing import Final

os.environ.setdefault('PYGAME_HIDE_SUPPORT_PROMPT', '1')

import pygame

_BACKGROUND: Final = (18, 20, 26)
_TEXT: Final = (235, 235, 240)
_DIMMED: Final = (150, 155, 165)
_TRACK: Final = (45, 49, 60)
_ACCENT: Final = (80, 160, 255)
# multiplied with the background image, so that the text stays readable
_BACKGROUND_TINT: Final = (90, 90, 90)

# The default font of pygame has no Asian characters
_FONTS: Final = 'nanumgothic,notosanscjkjp,notosansjp,dejavusans'

# Seconds the screen stays once the emulator is started, unless its window shows up before
_LAUNCH_TIMEOUT: Final = 10

_FPS: Final = 20


def read_status(path: Path, /) -> tuple[str, str] | None:
    """Return the state and the text, or None once the launcher is done."""
    try:
        lines = path.read_text(encoding='utf-8', errors='replace').splitlines()
    except OSError:
        return None

    return (lines[0], lines[1]) if len(lines) > 1 else None


def fit_text(font: pygame.font.Font, text: str, width: int, /) -> str:
    if font.size(text)[0] <= width:
        return text
    while text and font.size(f'{text}...')[0] > width:
        text = text[:-1]
    return f'{text}...'


def load_image(path: str, /) -> pygame.Surface | None:
    if not path:
        return None
    try:
        return pygame.image.load(path)
    except pygame.error, OSError:
        return None


class Screen:
    def __init__(self, title: str, system: str, logo: str, background: str, /) -> None:
        self.title = title
        self.system = system
        self.logo = load_image(logo)
        self.background = load_image(background)
        self.resize(pygame.display.get_desktop_sizes()[0])

    def resize(self, size: tuple[int, int], /) -> None:
        self.size = size
        self.surface = pygame.display.set_mode(size)
        width, height = size
        # the short side, for portrait screens
        unit = min(width, height)
        self.title_font = pygame.font.SysFont(_FONTS, max(22, unit // 18), bold=True)
        self.font = pygame.font.SysFont(_FONTS, max(16, unit // 32))
        self.backdrop = self._make_backdrop()
        self.bar = pygame.Rect(width // 4, height * 3 // 5, width // 2, max(4, unit // 120))

    def draw(self, text: str, /) -> None:
        width, _ = self.size
        self.surface.blit(self.backdrop, (0, 0))

        gap = self.font.get_height()
        bottom = self.bar.top - gap * 2
        bottom = self._draw_text(self.font, self.system, _DIMMED, bottom) - gap // 2

        if self.logo is None:
            self._draw_text(self.title_font, self.title, _TEXT, bottom)
        else:
            area = pygame.Rect(0, 0, width // 2, bottom * 3 // 5)
            area.midbottom = (width // 2, bottom)
            fitted = self.logo.get_rect().fit(area)
            logo = pygame.transform.smoothscale(self.logo.convert_alpha(), fitted.size)
            self.surface.blit(logo, fitted)

        self._draw_text(self.font, text, _TEXT, self.bar.bottom + gap * 2)
        self._draw_bar(0)
        pygame.display.flip()

    def animate(self, elapsed: float, /) -> None:
        # only the bar moves, a full redraw would take CPU time from the emulator on small boards
        self._draw_bar(elapsed)
        pygame.display.update(self.bar)

    def _make_backdrop(self) -> pygame.Surface:
        backdrop = pygame.Surface(self.size)
        backdrop.fill(_BACKGROUND)

        if self.background is not None:
            # cover the whole screen and crop what is left over, as the themes do
            width, height = self.background.get_size()
            scale = max(self.size[0] / width, self.size[1] / height)
            image = pygame.transform.smoothscale(
                self.background.convert(), (round(width * scale), round(height * scale))
            )
            backdrop.blit(image, image.get_rect(center=backdrop.get_rect().center))
            backdrop.fill(_BACKGROUND_TINT, special_flags=pygame.BLEND_RGB_MULT)

        return backdrop

    def _draw_text(self, font: pygame.font.Font, text: str, colour: tuple[int, int, int], bottom: int, /) -> int:
        width, _ = self.size
        image = font.render(fit_text(font, text, width * 9 // 10), True, colour)
        return self.surface.blit(image, image.get_rect(midbottom=(width // 2, bottom))).top

    def _draw_bar(self, elapsed: float, /) -> None:
        # the length of a launch is unknown, so the bar only shows that it is alive
        size = self.bar.width // 4
        position = abs((elapsed * 0.6) % 2 - 1)
        pygame.draw.rect(self.surface, _TRACK, self.bar)
        pygame.draw.rect(
            self.surface,
            _ACCENT,
            (self.bar.x + int((self.bar.width - size) * position), self.bar.y, size, self.bar.height),
        )


def main() -> None:
    status_path, title, system, logo, background = sys.argv[1:6]
    path = Path(status_path)
    parent = os.getppid()

    # no pygame.init(), it would also open the audio and the gamepads
    pygame.display.init()
    pygame.font.init()

    # the emulator may have been started while pygame was loading, don't cover it
    status = read_status(path)
    if status is None or status[0] == 'launch':
        return

    screen = Screen(title, system, logo, background)
    pygame.display.set_caption('Loading')
    pygame.mouse.set_visible(False)

    clock = pygame.time.Clock()
    start = time.monotonic()
    launched: float | None = None
    had_focus = False
    drawn: str | None = None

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

        if text != drawn:
            screen.draw(text)
            drawn = text

        screen.animate(now - start)
        clock.tick(_FPS)


if __name__ == '__main__':
    main()
