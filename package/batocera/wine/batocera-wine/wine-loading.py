#!/usr/bin/python

# Loading screen of batocera-wine, usage: wine-loading <status file> <title>
# The first line of the status file is the state: "step" or "launch"
# The other lines are the text to show, a leading "!" marks a warning

import os
import sys
import time

os.environ.setdefault("PYGAME_HIDE_SUPPORT_PROMPT", "1")

import pygame

# colours of the Windows blue screen
BACKGROUND = (0, 0, 170)
TITLE_BACKGROUND = (166, 166, 166)
WARNING_BACKGROUND = (170, 0, 0)
TEXT = (255, 255, 255)

# seconds the screen stays once the game is started, unless its window shows up before
LAUNCH_TIMEOUT = 10

def read_status(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as status:
            lines = status.read().splitlines()
    except FileNotFoundError:
        return None
    except OSError:
        return []
    return lines

def fit(font, text, width):
    if font.size(text)[0] <= width:
        return text
    while text and font.size(text + "...")[0] > width:
        text = text[:-1]
    return text + "..."

def draw(screen, font, title, lines, elapsed):
    width, height = screen.get_size()
    screen.fill(BACKGROUND)

    text = font.render(" " + fit(font, title, width * 8 // 10) + " ", True, BACKGROUND, TITLE_BACKGROUND)
    screen.blit(text, ((width - text.get_width()) // 2, height * 2 // 5 - text.get_height()))

    # the length of a step is unknown, so the bar only shows that it is alive
    bar = pygame.Rect(width // 4, height // 2, width // 2, max(8, height // 60))
    pygame.draw.rect(screen, TITLE_BACKGROUND, bar.inflate(6, 6), 1)
    size = bar.width // 4
    position = abs((elapsed * 0.6) % 2 - 1)
    pygame.draw.rect(screen, TEXT, (bar.x + int((bar.width - size) * position), bar.y, size, bar.height))

    y = bar.bottom + height // 24
    for line in lines:
        background = BACKGROUND
        if line.startswith("!"):
            line = line[1:]
            background = WARNING_BACKGROUND
        text = font.render(fit(font, line, width * 9 // 10), True, TEXT, background)
        screen.blit(text, ((width - text.get_width()) // 2, y))
        y += text.get_height() * 5 // 4

    pygame.display.flip()

def main():
    status_file, title = sys.argv[1:3]
    parent = os.getppid()

    # no pygame.init(), it would also open the audio and the gamepads
    pygame.display.init()
    pygame.font.init()
    info = pygame.display.Info()
    screen = pygame.display.set_mode((info.current_w, info.current_h))
    pygame.display.set_caption("Loading")
    pygame.mouse.set_visible(False)

    font = pygame.font.SysFont("Lucida Console", max(24, screen.get_height() // 33), bold=True)
    clock = pygame.time.Clock()
    start = time.monotonic()
    launched = None
    lines = []

    # the parent changes when batocera-wine is gone
    while os.getppid() == parent:
        status = read_status(status_file)
        if status is None:
            break
        # empty while it is being written
        if status:
            lines = status[1:]
            if status[0] == "launch" and launched is None:
                launched = time.monotonic()

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                return
            # wineboot has windows too, only the one of the game counts
            if event.type == pygame.WINDOWFOCUSLOST and launched is not None:
                return

        if launched is not None and time.monotonic() - launched > LAUNCH_TIMEOUT:
            break

        draw(screen, font, title, lines, time.monotonic() - start)
        clock.tick(20)

if __name__ == "__main__":
    main()
