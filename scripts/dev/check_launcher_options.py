#!/usr/bin/env python3
"""Check the options ES offers against the ones batocera-launch reads.

    check_launcher_options.py                  check everything
    check_launcher_options.py dolphin vice     only these emulators or cores

Reports:

  * unused: an option a .emulator.yml or .core.yml offers that the code for that
    emulator or core never names
  * undeclared: an option the code of an emulator or core reads that no yml
    offers for it (often a hidden batocera.conf setting, so only a hint)
  * missing: an emulator in a yml with no launcher, or a launcher with no yml

Nothing is imported or run. Keys built at run time are matched by pattern, and
options read outside python-src (ES, shell scripts) show up as unused.
"""

from __future__ import annotations

import argparse
import ast
import re
import sys
import tomllib
from collections import defaultdict
from functools import cache
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
PYTHON_SRC = ROOT / 'python-src'
YML_DIRS = (ROOT / 'package', PYTHON_SRC)
FRAMEWORK = PYTHON_SRC / 'batocera-launch' / 'batocera_launch'
EMULATORS = FRAMEWORK / 'emulators'
LIBRETRO = PYTHON_SRC / 'batocera-launch-libretro' / 'batocera_launch_libretro'
CORES = LIBRETRO / 'cores'

# Settings an emulator reads outside python, with the shell function that reads them
SHELL_READERS = {'wine': (ROOT / 'package/batocera/wine/batocera-wine/batocera-wine', r'get_setting\s+')}
MAME = {'mame', 'mess', 'mamevirtual'}
# Typed getters only Config has; .get and [] also belong to dicts and ini files
TYPED_GETTERS = {'get_bool', 'get_str', 'get_int', 'get_float'}
# Settings ES or batocera-launch provide without a yml entry
BUILTIN = re.compile(r'^(controllers|display|netplay|system|retroarch|retroarchcore|retroachievements)\.|^use_|^(core|emulator|retroachievements|state_slot|state_filename|incrementalsavestates)$')
# `except A, B:`
BARE_EXCEPT = re.compile(r'^(\s*except\*? )([\w.]+(?:, *[\w.]+)+):', re.M)


def python_files(directory: Path) -> set[Path]:
    return {path for path in directory.rglob('*.py') if 'tests' not in path.parts}


def module_path(module: str) -> Path | None:
    """Return the file or package directory of a module in python-src."""
    top, *rest = module.split('.')
    for base in PYTHON_SRC.glob(f'*/{top}'):
        path = base.joinpath(*rest)
        if path.is_dir():
            return path
        if path.with_suffix('.py').is_file():
            return path.with_suffix('.py')
    return None


@cache
def parse(path: Path) -> ast.Module:
    source = path.read_text(encoding='utf-8')
    # the launcher targets Python 3.14, parenthesise for older interpreters
    return ast.parse(BARE_EXCEPT.sub(r'\1(\2):', source), str(path))


def imports(path: Path) -> set[Path]:
    """Return the emulator, core and helper package files a file imports."""
    found: set[Path] = set()
    for node in ast.walk(parse(path)):
        targets: list[Path | None] = []
        if isinstance(node, ast.ImportFrom) and node.level:
            base = path.parents[node.level - 1]
            if node.module:
                base = base.joinpath(*node.module.split('.'))
            for target in [base, *(base / alias.name for alias in node.names)]:
                targets.append(target if target.is_dir() else target.with_suffix('.py'))
        elif isinstance(node, ast.ImportFrom) and node.module:
            targets = [module_path(node.module), *(module_path(f'{node.module}.{a.name}') for a in node.names)]

        for target in targets:
            if target is None or not target.exists() or target in (FRAMEWORK, LIBRETRO, CORES, EMULATORS):
                continue
            if target.name == '__init__.py':
                continue
            if target.is_relative_to(FRAMEWORK) and not target.is_relative_to(EMULATORS):
                continue
            found |= python_files(target) if target.is_dir() else {target}
    return found


def with_imports(files: set[Path]) -> set[Path]:
    todo = list(files)
    seen = set(files)
    while todo:
        for path in imports(todo.pop()) - seen:
            # the libretro package is shared by every core, it is added separately
            if path.is_relative_to(LIBRETRO) and not path.is_relative_to(CORES):
                continue
            seen.add(path)
            todo.append(path)
    return seen


def pattern_of(node: ast.expr) -> str | None:
    """Return a regex for a string or f-string key."""
    if isinstance(node, ast.Constant) and isinstance(node.value, str):
        return re.escape(node.value)
    if isinstance(node, ast.JoinedStr):
        pattern = ''.join(
            re.escape(part.value) if isinstance(part, ast.Constant) else '.+' for part in node.values
        )
        # an f-string that is nearly all placeholders would match any option
        return pattern if len(pattern.replace('.+', '').replace('\\', '')) >= 3 else None
    return None


@cache
def names_in(path: Path) -> tuple[frozenset[str], tuple[str, ...]]:
    """Return every string in a file, and the patterns of its f-strings and prefixes."""
    strings: set[str] = set()
    patterns: list[str] = []
    for node in ast.walk(parse(path)):
        if isinstance(node, ast.Constant) and isinstance(node.value, str):
            strings.add(node.value)
        elif isinstance(node, ast.JoinedStr) and (pattern := pattern_of(node)):
            patterns.append(pattern)
        elif isinstance(node, ast.keyword) and node.arg == 'starts_with' and (prefix := pattern_of(node.value)):
            patterns.append(prefix + '.*')
    return frozenset(strings), tuple(patterns)


def is_config(node: ast.expr) -> bool:
    name = node.attr if isinstance(node, ast.Attribute) else getattr(node, 'id', None)
    return name == 'system_config' or (name == 'config' and isinstance(node, ast.Attribute))


@cache
def reads_in(path: Path) -> tuple[tuple[str, int], ...]:
    """Return (key, line) for each setting a file reads under a fixed name."""
    reads: list[tuple[str, int]] = []
    for node in ast.walk(parse(path)):
        key: ast.expr | None = None
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.args:
            # es_settings are EmulationStation's own, not options offered per emulator
            if getattr(node.func.value, 'attr', getattr(node.func.value, 'id', None)) == 'es_settings':
                continue
            if node.func.attr in TYPED_GETTERS or (node.func.attr == 'get' and is_config(node.func.value)):
                key = node.args[0]
            elif node.func.attr == 'set_from_config' and len(node.args) > 1:
                key = node.args[1]
        elif isinstance(node, ast.Subscript) and isinstance(node.ctx, ast.Load) and is_config(node.value):
            key = node.slice
        if isinstance(key, ast.Constant) and isinstance(key.value, str):
            reads.append((key.value, key.lineno))
    return tuple(reads)


@cache
def prefixes_in(path: Path) -> frozenset[str]:
    """Return the class constants of a file used to build keys, such as CONFIG_PREFIX."""
    return frozenset(
        node.value.value
        for node in ast.walk(parse(path))
        if isinstance(node, ast.AnnAssign)
        and getattr(node.target, 'id', '').endswith('PREFIX')
        and isinstance(node.value, ast.Constant)
        and isinstance(node.value.value, str)
    )


def is_named(option: str, files: set[Path]) -> bool:
    for prefix in frozenset().union(*(prefixes_in(path) for path in files)):
        key = option.removeprefix(f'{prefix}_')
        if key != option and any(key in names_in(path)[0] for path in files):
            return True
    for path in files:
        strings, patterns = names_in(path)
        if option in strings or any(re.fullmatch(pattern, option) for pattern in patterns):
            return True
    return False


def is_read_by_shell(emulator: str, option: str) -> bool:
    if emulator not in SHELL_READERS:
        return False
    script, reader = SHELL_READERS[emulator]
    return re.search(rf'{reader}{re.escape(option)}\b', script.read_text(encoding='utf-8')) is not None


def load_launchers() -> tuple[dict[str, set[Path]], dict[str, set[Path]]]:
    """Return the source files of each emulator and each libretro core."""
    groups = {'batocera_launch.emulators': defaultdict(set), 'batocera_launch_libretro.cores': defaultdict(set)}
    for pyproject in PYTHON_SRC.glob('*/pyproject.toml'):
        entry_points = tomllib.loads(pyproject.read_text(encoding='utf-8'))['project'].get('entry-points', {})
        for group, launchers in groups.items():
            for name, target in entry_points.get(group, {}).items():
                path = module_path(target.partition(':')[0])
                if path is None:
                    sys.exit(f'{pyproject}: cannot find {target}')
                if path == LIBRETRO:
                    launchers[name] |= set()
                elif path.is_dir():
                    launchers[name] |= python_files(path)
                elif path.name == '__init__.py':
                    launchers[name] |= python_files(path.parent)
                else:
                    launchers[name] |= {path}
    emulators, cores = groups.values()
    return (
        {name: with_imports(files) for name, files in emulators.items()},
        {name: with_imports(files) for name, files in cores.items()},
    )


def load_options() -> tuple[dict[tuple[str, str | None], dict[str, Path]], dict[str, Path]]:
    """Return the options of each (emulator, core), and the shared and global ones."""
    declared: dict[tuple[str, str | None], dict[str, Path]] = defaultdict(dict)
    shared: dict[str, Path] = {}

    def add(owner: tuple[str, str | None], info: dict, path: Path) -> None:
        options = shared if owner[0].startswith('_') else declared[owner]
        for option in info.get('custom_features') or {}:
            options[option] = path
        for system in info.get('systems') or []:
            if isinstance(system, dict):
                for option in system.get('custom_features') or {}:
                    options[option] = path

    for directory in YML_DIRS:
        for path in sorted([*directory.rglob('*.emulator.yml'), *directory.rglob('*.core.yml')]):
            *names, emulator, kind = path.stem.split('.')
            info = yaml.safe_load(path.read_text(encoding='utf-8')) or {}
            core = names[-1] if kind == 'core' else None
            add((emulator, core), info, path)
            for core_name, core_info in (info.get('cores') or {}).items():
                add((emulator, core_name), core_info or {}, path)
    return declared, shared


def load_aliases() -> dict[str, str]:
    """Return the yml names ES runs with another emulator, such as dosbox-x with dosboxx."""
    aliases: dict[str, str] = {}
    for directory in YML_DIRS:
        for path in directory.rglob('*.emulator.yml'):
            info = yaml.safe_load(path.read_text(encoding='utf-8')) or {}
            for system in info.get('systems') or []:
                if isinstance(system, dict) and 'as_emulator' in system:
                    aliases[path.stem.split('.')[-2]] = system['as_emulator']
    return aliases


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('names', nargs='*', help='emulators or cores to check (default: all)')
    parser.add_argument('--no-undeclared', action='store_true', help='leave out the undeclared hints')
    parser.add_argument('--mame', action='store_true', help='include MAME, which is left out by default')
    args = parser.parse_args()

    emulators, cores = load_launchers()
    declared, shared = load_options()

    framework = {path for path in python_files(FRAMEWORK) if not path.is_relative_to(EMULATORS)}
    libretro = {path for path in python_files(LIBRETRO) if not path.is_relative_to(CORES)}
    every_file = framework | libretro | set().union(*emulators.values(), *cores.values())

    def wanted(emulator: str, core: str | None) -> bool:
        if args.names:
            return emulator in args.names or core in args.names
        return args.mame or not ({emulator, core} & MAME)

    def files_of(emulator: str, core: str | None) -> set[Path]:
        if emulator != 'libretro':
            return emulators.get(emulator, set())
        names = [core] if core else list(cores)
        # libretro MAME is registered as an emulator of its own
        return libretro.union(*(cores.get(n, set()) | emulators.get(n, set()) for n in names))

    def label(emulator: str, core: str | None) -> str:
        return f'{emulator}/{core}' if core else emulator

    unused: list[str] = []
    for (emulator, core), options in sorted(declared.items(), key=lambda item: label(*item[0])):
        if not wanted(emulator, core) or emulator not in emulators:
            continue
        # an emulator level option may be read by any of its cores
        files = framework | files_of(emulator, core)
        unused += [
            f'{label(emulator, core)}: {option}  ({path.relative_to(ROOT).as_posix()})'
            for option, path in sorted(options.items())
            if not is_named(option, files) and not is_read_by_shell(emulator, option)
        ]
    if not args.names:
        unused += [
            f'shared: {option}  ({path.relative_to(ROOT).as_posix()})'
            for option, path in sorted(shared.items())
            if not is_named(option, every_file)
        ]

    declared_emulators = {emulator for emulator, _ in declared}
    # yml files without options are not in declared
    for directory in YML_DIRS:
        declared_emulators |= {p.stem.split('.')[-2] for p in directory.rglob('*.emulator.yml')}
    declared_emulators = {name for name in declared_emulators if not name.startswith('_')}
    undeclared: list[str] = []
    if not args.no_undeclared:
        owners = [(name, None) for name in emulators if name != 'libretro'] + [('libretro', name) for name in cores]
        for emulator, core in sorted(owners, key=lambda owner: label(*owner)):
            # other names for the MAME launcher, ES offers their options under mame
            if (core or emulator) in MAME - {'mame'}:
                continue
            # without a yml every read would be listed, "missing" reports those
            if not wanted(emulator, core) or (core is None and emulator not in declared_emulators):
                continue
            # a core is offered its own options and the emulator ones; an emulator, those of all its cores
            offered = set(shared)
            for (owner, owner_core), options in declared.items():
                libretro_mame = core is None and owner == 'libretro' and owner_core == emulator
                if libretro_mame or (owner == emulator and (core is None or owner_core in (None, core))):
                    offered |= options.keys()
            own = cores[core] if core else emulators[emulator]
            seen: set[str] = set()
            for path in sorted(own):
                for key, line in reads_in(path):
                    if key not in offered and key not in seen and not BUILTIN.search(key):
                        seen.add(key)
                        undeclared.append(
                            f'{label(emulator, core)}: {key}  ({path.relative_to(ROOT).as_posix()}:{line})'
                        )

    missing: list[str] = []
    aliases = load_aliases()
    declared_emulators = {aliases.get(name, name) for name in declared_emulators}
    for name in sorted(declared_emulators - set(emulators)):
        if wanted(name, None):
            missing.append(f'{name}: has a yml but no launcher')
    for name in sorted(set(emulators) - declared_emulators):
        if wanted(name, None):
            missing.append(f'{name}: has a launcher but no .emulator.yml')

    for title, lines in (('unused', unused), ('undeclared', undeclared), ('missing', missing)):
        print(f'\n== {title} ({len(lines)}) ==')
        print('\n'.join(lines))

    return 1 if unused or missing else 0


if __name__ == '__main__':
    sys.exit(main())
