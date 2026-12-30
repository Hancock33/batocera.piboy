# batocera-test

Starts every emulator, libretro core and port on a Batocera machine, checks
that each one runs and exits, and writes a report with screenshots and logs.

It runs on the Batocera machine itself, not on the build host.

## Quick start

1. Copy some games to `/userdata/roms`. One per system is enough: anything
   without a game is mostly skipped, see [Results](#results).
2. Quit any running game. EmulationStation can stay open.
3. Log in over SSH and list what would be tested:

   ```sh
   batocera-test --list
   ```

4. Try one emulator first:

   ```sh
   batocera-test --emulator libretro --core snes9x
   ```

5. Run everything, in the background so that it carries on if the SSH
   connection closes:

   ```sh
   nohup batocera-test > /userdata/batocera-test.log 2>&1 &
   tail -f /userdata/batocera-test.log
   ```

6. Open the [report](#report).

Do not use the machine during the tests: games take over the screen, and the
exit hotkey goes to whichever window has the focus.

### On an image with an older version

Copy `src/batocera-test` to `/userdata/system` on the machine and run it from
there, with the same options:

```sh
python /userdata/system/batocera-test --list
```

## What a test does

1. Picks a game.
2. Starts it with `batocera-launch`, forcing the emulator and core. Autosave is
   off, so save states made on exit are neither loaded nor replaced.
3. Waits up to 120 seconds for the emulator to start, then lets it run for
   15 seconds.
4. Takes a screenshot.
5. Sends the exit hotkey, twice if needed, and waits up to 20 seconds.
6. Kills whatever is still running, and goes on to the next test.

A test that passes takes about 20 seconds plus the loading time, so allow
roughly 35 minutes per 100 tests.

Each emulator/core is tested once, on one system there is a game for, preferably
one it is the default of. `--all-systems` tests it on every system it supports,
which takes much longer.

## Groups

| Group | Contents |
| --- | --- |
| `emulators` | Standalone emulators, and whatever is in no other group, such as Wine and Steam |
| `cores` | Libretro cores, including those that run ports or engines |
| `ports` | Games ported to Linux |
| `engines` | Engines and players of game content, such as ScummVM, EasyRPG and VPinball |
| `streaming` | Moonlight and Xbox Cloud Gaming (Greenlight) |

```sh
batocera-test --group ports
batocera-test --group engines streaming
```

## Options

| Option | Effect |
| --- | --- |
| `--list` | Only list what would be tested |
| `--group NAME...` | Only these groups |
| `--system NAME...` | Only these systems, such as `snes` |
| `--emulator NAME...` | Only these emulators; `libretro` for all the cores |
| `--core NAME...` | Only these cores |
| `--skip NAME...` | Leave out these systems, emulators or cores |
| `--all-systems` | Test an emulator/core on each of its systems |
| `-t`, `--time SECONDS` | How long each game runs (default: 15) |
| `--start-timeout SECONDS` | How long the emulator has to start (default: 120) |
| `--exit-timeout SECONDS` | How long the emulator has to exit (default: 20) |
| `--no-screenshots` | Take no screenshots |
| `--stop-es` | Stop EmulationStation during the tests, to free its memory. Always done on boards without a compositor |
| `--resume DIR` | Carry on with an unfinished run, see [below](#interrupted-runs) |

Options that select tests can be combined, and a test has to match all of them:

```sh
batocera-test --group emulators --system psx ps2 --skip duckstation
```

## Choosing the games

By default, the first game in alphabetical order is used, from the folder
closest to the top of the system's ROM folder. MAME BIOS and device files are
skipped, and Doom add-ons (PWAD), unlicensed games and bad dumps are only used
when there is nothing else. If the choice is still a bad one, set the games in
`/userdata/system/gamesToTest.yml`:

```yaml
fbneo:
  - /userdata/roms/fbneo/dino.zip
  - /userdata/roms/fbneo/sfa3.zip
psx:
  - /userdata/roms/psx/Road Rash.PBP
```

The `piboy` system is never tested, as its scripts control the machine, such as
the fan.

Every game listed for the system is tested. Systems not in the file still use
the first game found.

## Report

Each run has its own folder, `/userdata/reportTest/batocera-test_<date>/`:

| File | Contents |
| --- | --- |
| `report.html` | Results with screenshots and links to the logs |
| `report.txt` | The same results as plain text |
| `results.json` | The same results as data, also used by `--resume` |
| `logs/` | Output of the launcher and the emulator for each test |
| `screenshots/` | One picture per game that ran |

Copy the whole folder to a computer to open `report.html`, for example over the
network share. The report is updated after every test, so it can be read during
the run.

### Results

| Result | Meaning |
| --- | --- |
| `START FAILED` | It crashed, quit by itself or never started |
| `INTERRUPTED` | The test never ended: the machine froze, rebooted or lost power |
| `EXIT CRASH` | It ran, but crashed on exit |
| `EXIT FAILED` | It ran, but had to be killed or left processes running |
| `PASS` | It started, ran and exited |
| `CORE LOADS` | No game was found, but the libretro core loads |
| `NO GAME` | Not tested, as no game was found |

The first four count as failures.

`PASS` does not mean that the picture is right: an emulator showing a black
screen or an error message passes too. Check the screenshots.

For streaming clients, `PASS` means that the client opens and closes, not that a
stream works.

### Exit status

| Status | Meaning |
| --- | --- |
| 0 | No failures |
| 1 | At least one failure, or the tests could not start |
| 2 | Wrong options |
| 130 | Interrupted |

## Interrupted runs

`Ctrl+C` stops the current game and ends the run. To carry on, give the report
folder, **with the same selection options as the first time**, as they are not
saved:

```sh
batocera-test --group ports --resume /userdata/reportTest/batocera-test_2026-12-30_14h05.10
```

If a test froze the machine, reboot and resume the same way. That test is
reported as `INTERRUPTED` and is not run again.

Tests that already have a result are not repeated, even failed ones. To test
something again, start a new run with `--emulator` or `--core`.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| `a game is running, quit it first` | Quit the game, then start again |
| `nothing to test` | Check the names given to the options, with `--list` |
| `NO GAME` although there are games | Check that the emulator supports their extension, and that they are in the folder of the system |
| `START FAILED` with `no emulator started` | Slow storage or a first start of Wine: raise `--start-timeout` |
| `START FAILED` with `exited by itself` | Often a missing BIOS or a bad game: read the log of the test |
| `EXIT FAILED` on a slow machine | Raise `--exit-timeout`, or `--time` if the game is still loading when asked to quit |
| `EXIT FAILED` although the hotkey works in the game | Try `--no-screenshots`: before December 31, 2026, the flash of a screenshot took the keyboard focus from the game |
| No screenshots | Run `batocera-screenshot /tmp/test.png` while a game runs, to see if it works on this board |
| EmulationStation does not come back after `--stop-es` | Run `/etc/init.d/S31emulationstation restart` |

## Maintenance

- Emulators, cores and systems come from the `es_systems.cfg` files on the
  machine, so new ones are tested without changing the script.
- Ports are recognised by `hardware: port` in `es_systems.yml`. A port on a
  system with another hardware type goes in `PORTS`, in the script.
- New engines and streaming clients go in `ENGINES` and `STREAMING`.
- A client that starts without a game and is not in `es_systems.cfg` goes in
  `GAMELESS`.
- Update `BATOCERA_TEST_VERSION` in `batocera-test.mk` when the script changes.
