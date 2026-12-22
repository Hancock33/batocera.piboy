#!/usr/bin/env python3
"""Load the config and recipes of every supported board and report what is wrong.

    check_defconfigs.py                 check every configs/*.board
    check_defconfigs.py x86_64 piboy4   check only these

Nothing is built. Fails when:

  * a select in this tree names an option that is not defined anywhere
  * a board, or a file it includes, can't be read
  * Buildroot can't load the config, or finds a recursive dependency
  * a config enables an option Buildroot has removed (BR2_LEGACY)
  * a .mk file can't be read, or a package depends on one that does not exist,
    is not selected in Config.in, or depends back on it

Options a board sets that are missing from the loaded config, usually because
of an unmet dependency, are only warnings.
"""

from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONFIGS = ROOT / 'configs'

DEFINED = re.compile(r'^\s*(?:menu)?config\s+(\w+)', re.M)
SELECTED = re.compile(r'^\s*select\s+(\w+)', re.M)
SETTING = re.compile(r'^(BR2_\w+)=(.*)$')
UNSET = re.compile(r'^# (BR2_\w+) is not set$')
LOAD_ERROR = re.compile(r'recursive dependency detected|:\s*error:')
RECIPE_ERROR = re.compile(r'\*\*\* |^make.*Circular .* dependency dropped')


def annotate(level: str, message: str) -> None:
    """Print a message, as an annotation when running in GitHub Actions."""
    if os.environ.get('GITHUB_ACTIONS'):
        print(f'::{level}::{message}', flush=True)
    else:
        print(f'{level}: {message}', flush=True)


def config_files(*tops: Path) -> list[Path]:
    return [path for top in tops for path in top.rglob('Config*.in*') if path.is_file()]


def undefined_selects() -> list[str]:
    own = [ROOT / 'Config.in', *config_files(ROOT / 'package', ROOT / 'python-src')]
    # Not a search of all of buildroot/: output and dl can be inside it
    dirs = ('arch', 'boot', 'fs', 'linux', 'package', 'support', 'system', 'toolchain', 'utils')
    buildroot = [*(ROOT / 'buildroot').glob('Config.in*'), *config_files(*(ROOT / 'buildroot' / d for d in dirs))]

    defined: set[str] = set()
    selected: dict[str, Path] = {}
    for path in own:
        text = path.read_text(encoding='utf-8')
        defined.update(DEFINED.findall(text))
        for name in SELECTED.findall(text):
            selected.setdefault(name, path)
    for path in buildroot:
        defined.update(DEFINED.findall(path.read_text(encoding='utf-8')))

    return [
        f'{path.relative_to(ROOT).as_posix()}: selects {name}, which is not defined'
        for name, path in sorted(selected.items())
        if name not in defined
    ]


def read_settings(text: str) -> dict[str, str]:
    """Return the settings of a config; the last line for an option wins."""
    settings: dict[str, str] = {}
    for line in text.splitlines():
        if match := SETTING.match(line):
            settings[match[1]] = match[2].strip()
        elif match := UNSET.match(line):
            settings[match[1]] = 'n'
    return settings


def lost_settings(wanted: dict[str, str], loaded: dict[str, str]) -> list[str]:
    lost: list[str] = []
    for name, value in wanted.items():
        # An option that is off, or an empty string, may be left out
        actual = loaded.get(name, '""' if value == '""' else 'n')
        if actual != value:
            lost.append(f'{name}={value} became {actual if name in loaded else "unset"}')
    return lost


def check_recipes(target: str, output: Path) -> bool:
    """Read the .mk files, and follow the dependencies of every enabled package."""
    result = subprocess.run(
        # Buildroot only checks the dependencies by itself in a full build
        ['make', '--no-print-directory', '-C', output, 'BR_FORCE_CHECK_DEPENDENCIES=YES', 'show-build-order'],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        env={**os.environ, 'LC_ALL': 'C'},
        text=True,
        check=False,
    )
    errors = [line for line in result.stdout.splitlines() if RECIPE_ERROR.search(line)]
    if result.returncode or errors:
        print(result.stdout[-5000:])
        annotate('error', f'{target}: {errors[0] if errors else "the recipes could not be read, see the log"}')
        return False
    return True


def check_target(target: str, tmp: Path) -> bool:
    print(f'== {target}', flush=True)
    user = tmp / 'user_defconfig'
    user.touch()
    defconfig = tmp / f'{target}_defconfig'
    output = tmp / target

    # The form the Makefile uses; build.sh below uses the other one
    board = CONFIGS / f'batocera-{target}.board'
    result = subprocess.run(
        ['sh', CONFIGS / 'createDefconfig.sh', board, user, defconfig],
        stderr=subprocess.PIPE,
        text=True,
        check=False,
    )
    # A missing include only shows up as a message
    if result.returncode or result.stderr:
        annotate('error', f'{target}: createDefconfig.sh failed: {" / ".join(result.stderr.splitlines())}')
        return False

    result = subprocess.run(
        ['bash', ROOT / 'build.sh', output, target],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        check=False,
    )
    errors = [line for line in result.stdout.splitlines() if LOAD_ERROR.search(line)]
    config = output / '.config'
    if result.returncode or errors or not config.is_file():
        print(result.stdout)
        annotate('error', f'{target}: {errors[0] if errors else "the config could not be loaded, see the log"}')
        return False

    loaded = read_settings(config.read_text(encoding='utf-8'))
    if loaded.get('BR2_LEGACY') == 'y':
        annotate('error', f'{target}: enables an option that Buildroot has removed, see Config.in.legacy')
        return False

    for message in lost_settings(read_settings(defconfig.read_text(encoding='utf-8')), loaded):
        annotate('warning', f'{target}: {message}')

    print(f'{target}: loaded, {sum(value == "y" for value in loaded.values())} options on', flush=True)
    return check_recipes(target, output)


def main() -> int:
    available = sorted(p.name.removeprefix('batocera-').removesuffix('.board') for p in CONFIGS.glob('batocera-*.board'))
    targets = sys.argv[1:] or available
    if unknown := [target for target in targets if target not in available]:
        print(f'Unknown target: {", ".join(unknown)} (available: {", ".join(available)})', file=sys.stderr)
        return 1
    if not (ROOT / 'buildroot' / 'Makefile').is_file():
        print('buildroot is empty, run: git submodule update --init', file=sys.stderr)
        return 1

    failed: list[str] = []
    for message in undefined_selects():
        annotate('error', message)
        failed = ['select lines']

    with tempfile.TemporaryDirectory(prefix='check-defconfigs-') as tmp:
        failed += [target for target in targets if not check_target(target, Path(tmp))]

    if failed:
        print(f'Failed: {", ".join(failed)}', file=sys.stderr)
        return 1
    print(f'All configs and recipes OK: {", ".join(targets)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
