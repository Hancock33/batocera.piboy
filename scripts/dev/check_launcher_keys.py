#!/usr/bin/env python3
"""Check the settings batocera-launch writes against the emulator source code.

check_launcher_options.py checks the ES options against batocera-launch. This
checks the other side: that each core option and config key batocera-launch
writes is still known to the emulator, core or port it is written for.

    check_launcher_keys.py --build-dir output/x86_64/build      after a build
    check_launcher_keys.py --fetch snes9x ppsspp                download the sources
    check_launcher_keys.py --source ppsspp=../ppsspp ppsspp     use a checkout

A --build-dir is preferred, as its sources have the patches applied. --fetch
keeps its downloads in --cache and does not apply patches, it only counts a key
found in a patch of the package.

Reports:

  * missing: a key that appears nowhere in the source, so probably does nothing
  * composed: only the end of the key appears, as when the source joins a prefix
    and a name (check by hand, only listed with --composed)
  * unchecked: an emulator or core with no source to check against

A key that is found may still be ignored: short names such as "width" match
almost any source. Values are not checked, and neither are keys built at run
time.

--new works the other way round, for libretro cores only: it lists the core
options in the source that batocera-launch never names.

    check_launcher_keys.py --build-dir DIR --new             not yet accepted
    check_launcher_keys.py --build-dir DIR --new --accept    accept them all

Accepted options are kept in check_launcher_keys.known, so that later runs only
report what a core has added. Keys a core builds from macros are not seen.
"""

from __future__ import annotations

import argparse
import ast
import os
import re
import shutil
import string
import subprocess
import sys
import tarfile
import urllib.request
from collections import defaultdict
from functools import cache
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from check_launcher_options import (  # noqa: E402
    CORES,
    LIBRETRO,
    MAME,
    ROOT,
    is_named,
    load_aliases,
    load_launchers,
    parse,
    python_files,
)

PACKAGES = ROOT / 'package'
KNOWN = Path(__file__).with_suffix('.known')
# { "key", "Description", ... in the option tables, or { "key", "Description; a|b" }
DEFINITION = re.compile(
    r'\{\s*"([A-Za-z0-9]+[_\-][\w\-]+)"\s*,\s*(?:"(?:[^"\\\n]|\\.)*"\s*,|"[^"\n]*;[^"\n]*")'
)
# Cores which do not write the key in a table hold it in a constant, or build it from a macro
COMMENT = re.compile(r'/\*.*?\*/', re.DOTALL)
CONSTANT = re.compile(
    r'(?:\bchar\b[\s\*]*(?:const\s+)?\w+\s*(?:\[\s*\])?\s*=|\.key\s*=|#[ \t]*define[ \t]+\w+[ \t])'
    r'\s*"([A-Za-z0-9]+[_\-][\w\-]+)"'
)
STRING_MACRO = re.compile(r'#[ \t]*define[ \t]+([A-Z][A-Z0-9_]+)[ \t]+"([\w\-]+)"')
CALL_MACRO = re.compile(r'#[ \t]*define[ \t]+([A-Z]\w+)\((\w+)\)[ \t]+"([\w\-]+)"[ \t]*\2\b')
JOINED = re.compile(r'(?<!define )\b([A-Z][A-Z0-9_]+)\b[ \t]*"([\w\-]*)"')
CALLED = re.compile(r'\b([A-Z]\w+)\(\s*"([\w\-]*)"\s*\)')
# Azahar: citra_setting(BaseKeys::name) is "citra_name"
HANA_FUNCTION = re.compile(r'\b(\w+)\(HanaString \w+\)\s*\{\s*return \(BOOST_HANA_STRING\("(\w+)"\)')
SETTERS = {'set', 'set_from_config', 'set_bool_from_config', 'set_int_from_config', 'set_float_from_config'}
# Objects holding settings, as opposed to environment variables, events and images
CONFIG_NAME = re.compile(r'conf|cfg|ini|settings|options|toml|yml|yaml|json|hotkeys|^gfx$', re.I)
CORE_OPTIONS = re.compile(r'core_?(options|settings)', re.I)
# Shipped as binaries, there is no source to check against
BINARY_ONLY = {'bigpemu', 'demul'}
# Emulators built from more packages than the one beside their yml
MORE_PACKAGES = {'mupen64plus': 'mupen64plus-*.mk'}
ALNUM = frozenset(string.ascii_letters + string.digits)
QUOTES = ('"', "'")
SOURCE_SUFFIXES = frozenset(
    '.c .cc .cpp .cxx .h .hh .hpp .hxx .inc .inl .m .mm .java .kt .rs .go .cs .py .js .ts .lua .sh .nim .d .zig '
    '.pas .qml .ui .xml .json .ini .cfg .toml .yml .yaml .info .def .in .txt'.split()
)


def progress(text: str = '') -> None:
    """Show what is being checked on one line of a terminal, or clear that line."""
    if sys.stderr.isatty():
        print(f'\r\033[K{text[: shutil.get_terminal_size().columns - 1]}', end='', file=sys.stderr, flush=True)


def note(text: str) -> None:
    progress()
    print(text, file=sys.stderr)


def root_name(node: ast.expr) -> str:
    """Return the name of the object in an expression such as self.config['a']['b']."""
    while isinstance(node, ast.Subscript):
        node = node.value
    if isinstance(node, ast.Attribute):
        return node.attr
    return node.id if isinstance(node, ast.Name) else ''


def text_of(node: ast.expr) -> str | None:
    return node.value if isinstance(node, ast.Constant) and isinstance(node.value, str) else None


@cache
def writes_in(path: Path) -> tuple[tuple[str, int, bool], ...]:
    """Return (key, line, is a core option) for each fixed key a file writes."""
    writes: list[tuple[str, int, bool]] = []

    def add(node: ast.expr, is_core: bool) -> None:
        if key := text_of(node):
            # id Tech config lines are written as "seta name"
            key = re.sub(r'^seta? ', '', key)
            writes.append((key, node.lineno, is_core))

    for node in ast.walk(parse(path)):
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.func.attr in SETTERS:
            name = root_name(node.func.value)
            if not CONFIG_NAME.search(name) or not node.args:
                continue
            is_core = bool(CORE_OPTIONS.search(name))
            if node.func.attr != 'set':
                # (name, config_name)
                add(node.args[0], is_core)
            elif len(node.args) >= 3:
                # (section, key, value)
                add(node.args[1], is_core)
            elif len(node.args) == 2:
                add(node.args[0], is_core)
        elif isinstance(node, ast.Subscript) and isinstance(node.ctx, ast.Store):
            name = root_name(node)
            # self.config is batocera-launch's own config, no emulator reads it
            if CONFIG_NAME.search(name) and name != 'system_config' and ast.unparse(node.value) != 'self.config':
                add(node.slice, bool(CORE_OPTIONS.search(name)))
        elif isinstance(node, ast.Dict):
            # gun and game dependent core options
            for key, value in zip(node.keys, node.values, strict=True):
                if key is not None and text_of(key) == 'mapcorekey':
                    add(value, True)
    return tuple(writes)


def replaced_lines(files: set[Path]) -> set[tuple[Path, int]]:
    """Return the lines of parent methods that a subclass replaces without calling them.

    A core built on another one, as DoubleCherryGB is on TGBDual, does not write
    the keys of the methods it replaces.
    """
    classes = {node.name: (path, node) for path in files for node in ast.walk(parse(path)) if isinstance(node, ast.ClassDef)}
    parents = {base.id for _, node in classes.values() for base in node.bases if isinstance(base, ast.Name)}
    lines: set[tuple[Path, int]] = set()
    for name, (child, node) in classes.items():
        # only a class nothing else here builds on is the one that runs
        if name in parents:
            continue
        own = {
            method.name
            for method in node.body
            if isinstance(method, ast.FunctionDef)
            and not any(isinstance(n, ast.Name) and n.id == 'super' for n in ast.walk(method))
        }
        for base in node.bases:
            if isinstance(base, ast.Name) and base.id in classes:
                path, parent = classes[base.id]
                # in one file, the parent can be a core of its own
                if path == child:
                    continue
                for method in parent.body:
                    if isinstance(method, ast.FunctionDef) and method.name in own:
                        lines |= {(path, n) for n in range(method.lineno, (method.end_lineno or method.lineno) + 1)}
    return lines


def outcome(test: ast.expr, name: str, siblings: set[str]) -> bool | None:
    """Return how a test comes out for one launcher, or None if it depends on more.

    Only comparisons of an emulator or core name with the names of the launchers
    sharing the file are decided, as in `self.config.core == 'bsnes_hd'`.
    """
    if isinstance(test, ast.UnaryOp) and isinstance(test.op, ast.Not):
        value = outcome(test.operand, name, siblings)
        return None if value is None else not value
    if isinstance(test, ast.BoolOp):
        values = [outcome(value, name, siblings) for value in test.values]
        # one operand settles it: False for and, True for or
        decisive = isinstance(test.op, ast.Or)
        if decisive in values:
            return decisive
        return None if None in values else not decisive
    if not (isinstance(test, ast.Compare) and len(test.ops) == 1):
        return None
    if not re.search(r'core|emu', ast.unparse(test.left)):
        return None
    right = test.comparators[0]
    items = right.elts if isinstance(right, ast.Tuple | ast.List | ast.Set) else [right]
    names = {item.value for item in items if isinstance(item, ast.Constant) and isinstance(item.value, str)}
    if not names or len(names) != len(items) or not names <= siblings:
        return None
    if isinstance(test.ops[0], ast.Eq | ast.In):
        return name in names
    if isinstance(test.ops[0], ast.NotEq | ast.NotIn):
        return name not in names
    return None


def untaken_lines(path: Path, name: str, siblings: set[str]) -> set[int]:
    """Return the lines of the branches in a shared file that one launcher never takes."""
    lines: set[int] = set()
    for node in ast.walk(parse(path)):
        if isinstance(node, ast.If) and (value := outcome(node.test, name, siblings)) is not None:
            for statement in node.orelse if value else node.body:
                lines.update(range(statement.lineno, (statement.end_lineno or statement.lineno) + 1))
    return lines


def variable(package: str, name: str, text: str) -> str | None:
    prefix = package.upper().replace('-', '_')
    match = re.search(rf'^{prefix}_{name}\s*=\s*(.+?)\s*$', text, re.M)
    return match[1] if match else None


def load_packages() -> dict[tuple[str, str | None], set[Path]]:
    """Return the .mk files of each (emulator, core), found by the yml files beside them."""
    packages: dict[tuple[str, str | None], set[Path]] = defaultdict(set)
    aliases = load_aliases()
    core_only: dict[str, set[Path]] = defaultdict(set)
    for path in [*PACKAGES.rglob('*.emulator.yml'), *PACKAGES.rglob('*.core.yml')]:
        *names, emulator, kind = path.stem.split('.')
        core = names[-1] if kind == 'core' else None
        makefiles = set(path.parent.glob('*.mk'))
        packages[(aliases.get(emulator, emulator), core)] |= makefiles
        if core:
            if emulator == 'libretro':
                core_only[core] |= makefiles
            else:
                packages[(core, None)] |= makefiles
    for emulator, pattern in MORE_PACKAGES.items():
        packages[(emulator, None)] |= set(PACKAGES.rglob(pattern))
    # a standalone emulator can share its name with a core, as amiberry does, and
    # then only its own package counts
    for name, makefiles in core_only.items():
        if not packages.get((name, None)):
            packages[(name, None)] = makefiles
    return packages


def expand(package: str, value: str, text: str) -> str:
    for _ in range(3):
        value = re.sub(
            r'\$\(([A-Z0-9_]+)\)',
            lambda m: variable(package, m[1].removeprefix(package.upper().replace('-', '_') + '_'), text) or m[0],
            value,
        )
    return value


def fetch(makefile: Path, cache_dir: Path) -> Path | None:
    """Download the source of a package, as its .mk describes it."""
    package = makefile.stem
    text = makefile.read_text(encoding='utf-8')
    version, site = variable(package, 'VERSION', text), variable(package, 'SITE', text)
    if not version or not site:
        return None
    version = expand(package, version, text)
    target = cache_dir / f'{package}-{version.replace("/", "_")}'
    if target.is_dir():
        return target
    partial = target.with_name(target.name + '.partial')
    shutil.rmtree(partial, ignore_errors=True)
    partial.mkdir(parents=True)
    note(f'fetching {package} {version}')

    try:
        if match := re.match(r'\$\(call (github|gitlab),([^,]+),([^,]+),(.+)\)$', site):
            host, owner, repo, ref = match.groups()
            ref = expand(package, ref, text)
            middle = 'archive' if host == 'github' else '-/archive'
            download(f'https://{host}.com/{owner}/{repo}/{middle}/{ref}.tar.gz', partial)
        elif variable(package, 'SITE_METHOD', text) == 'git' or site.endswith('.git'):
            git = ['git', '-C', str(partial)]
            subprocess.run([*git, 'init', '-q'], check=True)
            # submodules with relative addresses are found from origin
            subprocess.run([*git, 'remote', 'add', 'origin', expand(package, site, text)], check=True)
            subprocess.run([*git, 'fetch', '-q', '--depth=1', 'origin', version], check=True)
            subprocess.run([*git, 'checkout', '-q', 'FETCH_HEAD'], check=True)
            if variable(package, 'GIT_SUBMODULES', text) == 'YES':
                subprocess.run([*git, 'submodule', 'update', '-q', '--init', '--recursive', '--depth=1'], check=True)
        else:
            source = variable(package, 'SOURCE', text) or f'{package}-{version}.tar.gz'
            download(f'{expand(package, site, text).rstrip("/")}/{expand(package, source, text)}', partial)
    except (OSError, subprocess.CalledProcessError, tarfile.TarError, ValueError) as error:
        note(f'{package}: {error}')
        shutil.rmtree(partial, ignore_errors=True)
        return None
    partial.rename(target)
    return target


def download(url: str, directory: Path) -> None:
    with urllib.request.urlopen(url, timeout=120) as response:
        with tarfile.open(fileobj=response, mode='r|*') as archive:
            archive.extractall(directory, filter='data')


@cache
def build_dir_source(makefile: Path, build_dir: Path) -> Path | None:
    package = makefile.stem
    text = makefile.read_text(encoding='utf-8')
    version = variable(package, 'VERSION', text)
    if not version:
        return None
    path = build_dir / f'{package}-{expand(package, version, text).replace("/", "_")}'
    if path.is_dir():
        return path

    # the build may be older than the .mk, take its version of the package
    def owner(name: str) -> str:
        return max((p for p in package_names() if name.startswith(f'{p}-')), key=len, default='')

    others = [p for p in build_dir.glob(f'{package}-*') if p.is_dir() and owner(p.name) == package]
    if not others:
        return None
    newest = max(others, key=lambda p: p.stat().st_mtime)
    note(f'{package}: the .mk has {version}, checking {newest.name}')
    return newest


@cache
def package_names() -> frozenset[str]:
    return frozenset(path.stem for path in PACKAGES.rglob('*.mk'))


@cache
def source_text(directory: Path) -> str:
    parts: list[str] = []
    for folder, folders, names in os.walk(directory):
        folders[:] = [name for name in folders if name != '.git']
        for name in names:
            if os.path.splitext(name)[1].lower() not in SOURCE_SUFFIXES:
                continue
            path = os.path.join(folder, name)
            if os.path.isfile(path):
                with open(path, encoding='utf-8', errors='ignore') as source:
                    parts.append(source.read())
    return '\n'.join(parts)


@cache
def patch_text(makefile: Path) -> str:
    """Return the lines the patches of a package add."""
    return '\n'.join(
        line[1:]
        for patch in makefile.parent.rglob('*.patch')
        for line in patch.read_text(encoding='utf-8', errors='ignore').splitlines()
        if line.startswith('+')
    )


def has_word(word: str, text: str, *, start_only: bool = False) -> bool:
    """Return whether a word occurs without a letter or digit on either side.

    A pattern starting with a lookbehind makes re try every position of the text,
    str.find jumps between the matches.
    """
    index = text.find(word)
    while index != -1:
        end = index + len(word)
        if (start_only or text[index - 1 : index] not in ALNUM) and text[end : end + 1] not in ALNUM:
            return True
        index = text.find(word, index + 1)
    return False


@cache
def quoted(text: str) -> frozenset[str]:
    """Return what stands between two quotes, indexed once as each search reads the whole tree."""
    return frozenset(part for part in re.split('["\']', text) if len(part) <= 80)


def is_quoted(word: str, texts: list[str], separators: tuple[str, ...] = ('',)) -> bool:
    """Return whether a text holds the word as a whole string."""
    return any(separator + word in quoted(text) for text in texts for separator in separators)


def lookup(key: str, texts: list[str]) -> str:
    """Return found, composed or missing."""
    # Qt ini files add \default to a key, and join groups with /
    names = [key, key.split('\\')[0], key.rsplit('/', 1)[-1]]
    if any(has_word(name, text) for name in names if name for text in texts):
        return 'found'
    # numbered keys such as ISOPath0 are often written as "ISOPath{}"
    if (stem := key.rstrip('0123456789')) != key and len(stem) >= 4:
        if any(has_word(quote + stem, text, start_only=True) for text in texts for quote in QUOTES):
            return 'composed'
    # the key may be joined from a prefix and a name, or a name and a player number
    parts = re.split(r'([_\-.])', key)
    tails = [''.join(parts[i:]) for i in range(2, len(parts), 2)]
    if re.search(r'\d', key):
        tails.append(re.split(r'\d+', key)[-1].lstrip('_-.'))
    # a short end only counts with its separator, as in PREFIX "_rom" or "{}_subtype"
    end = ''.join(parts[-2:])
    if len(parts) > 2 and is_quoted(end, texts, ('', '{}', '%s')):
        return 'composed'
    for tail in tails:
        if len(tail) >= 4 and is_quoted(tail, texts, ('', '_', '-', '.')):
            return 'composed'
    return 'missing'


def option_keys(texts: list[str]) -> set[str]:
    """Return the strings in a core's sources which may be option keys."""
    texts = [COMMENT.sub(' ', text) for text in texts]
    strings = {name: value for text in texts for name, value in STRING_MACRO.findall(text)}
    calls = {name: value for text in texts for name, _, value in CALL_MACRO.findall(text)}
    builders = {name: value for text in texts for name, value in HANA_FUNCTION.findall(text)}

    keys: set[str] = set()
    starts: set[str] = set()  # macros which only begin a key

    # One pass over the text each: an emulator has thousands of macros
    def join(match: re.Match[str]) -> str:
        if match[1] not in strings:
            return match[0]
        starts.add(strings[match[1]])
        return f'"{strings[match[1]]}{match[2]}"'

    def call(match: re.Match[str]) -> str:
        return f'"{calls[match[1]]}{match[2]}"' if match[1] in calls else match[0]

    for text in texts:
        if strings:
            # NAME "_region" -> "reicast_region"
            text = JOINED.sub(join, text)
        if calls:
            text = CALLED.sub(call, text)
        keys.update(DEFINITION.findall(text), CONSTANT.findall(text))
        for name, start in builders.items():
            keys.update(start + key for key in re.findall(rf'\b{name}\(\s*(?:\w+::)+(\w+)\s*\)', text))
    return keys - starts


def prefix(key: str) -> str:
    return re.split(r'[_\-]', key, maxsplit=1)[0]


def report_new(found: dict[str, set[str]], accept: bool) -> int:
    """List the options that are not in the known file, or add them to it."""
    lines = KNOWN.read_text(encoding='utf-8').splitlines() if KNOWN.is_file() else []
    known = {line for line in lines if line and not line.startswith('#')}
    current = {f'{core}: {key}' for core, keys in found.items() for key in keys}
    new = sorted(current - known)
    if accept:
        header = '# Core options batocera-launch leaves alone, see check_launcher_keys.py --new'
        KNOWN.write_text('\n'.join([header, *sorted(known | current)]) + '\n', encoding='utf-8', newline='\n')
        print(f'accepted {len(new)} options in {KNOWN.name}')
        return 0
    print(f'\n== new ({len(new)}) ==')
    print('\n'.join(new))
    return 1 if new else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('names', nargs='*', help='emulators, cores or ports to check (default: all)')
    parser.add_argument('--build-dir', type=Path, help='Buildroot build directory with the extracted sources')
    parser.add_argument('--fetch', action='store_true', help='download sources not found elsewhere')
    parser.add_argument('--cache', type=Path, default=ROOT / 'output/launcher-sources', help='downloads (%(default)s)')
    parser.add_argument('--source', action='append', default=[], metavar='NAME=DIR', help='source of one launcher')
    parser.add_argument('--composed', action='store_true', help='list the composed keys too')
    parser.add_argument('--new', action='store_true', help='list core options batocera-launch never names')
    parser.add_argument('--accept', action='store_true', help='as --new, and stop reporting the options found')
    parser.add_argument('--mame', action='store_true', help='include MAME, which is left out by default')
    args = parser.parse_args()
    args.new |= args.accept

    if not (args.build_dir or args.fetch or args.source):
        parser.error('give --build-dir, --fetch or --source')
    if args.build_dir and not args.build_dir.is_dir():
        parser.error(f'{args.build_dir} is not a directory')
    # also accept the output directory that holds build/
    if args.build_dir and (args.build_dir / 'build').is_dir():
        args.build_dir /= 'build'
    given: dict[str, list[Path]] = defaultdict(list)
    for item in args.source:
        name, _, directory = item.partition('=')
        if not Path(directory).is_dir():
            parser.error(f'--source {item}: not a directory')
        given[name].append(Path(directory))

    emulators, cores = load_launchers()
    packages = load_packages()
    libretro = {path for path in python_files(LIBRETRO) if not path.is_relative_to(CORES)}
    retroarch = next(PACKAGES.rglob('retroarch.mk'))

    def sources(name: str, makefiles: set[Path]) -> list[str]:
        directories = list(given.get(name, []))
        if not directories and name in BINARY_ONLY:
            return []
        if not directories:
            for makefile in sorted(makefiles):
                found = build_dir_source(makefile, args.build_dir) if args.build_dir else None
                if found is None and args.fetch:
                    found = fetch(makefile, args.cache)
                if found:
                    directories.append(found)
        texts = [source_text(directory) for directory in directories]
        if texts:
            texts += [patch_text(makefile) for makefile in makefiles]
        return [text for text in texts if text]

    if args.new:
        found: dict[str, set[str]] = {}
        silent: list[str] = []
        for number, (core, files) in enumerate(sorted(cores.items()), 1):
            progress(f'[{number}/{len(cores)}] {core}')
            if (args.names and core not in args.names) or (not args.names and not args.mame and core in MAME):
                continue
            texts = sources(core, packages.get(('libretro', core)) or packages.get((core, None), set()))
            if not texts:
                silent.append(f'{core}: no source')
                continue
            options = option_keys(texts)
            if not options:
                silent.append(f'{core}: no option table recognised')
                continue
            # A core names its options alike, and the sources hold many other tables, so
            # only those starting like one batocera-launch sets, or like the core, count
            prefixes = {prefix(key) for key in options if is_named(key, files)} or {prefix(core)}
            options = {key for key in options if prefix(key) in prefixes}
            if not options:
                silent.append(f'{core}: cannot tell which strings are its options')
                continue
            found[core] = {key for key in options if not is_named(key, libretro | files)}
        progress()
        print(f'\n== not checked ({len(silent)}) ==')
        print('\n'.join(silent))
        print(f'\n{len(found)} cores checked')
        return report_new(found, args.accept) if found else 1

    # (label, emulator, core, files) with the files libretro cores share under retroarch
    owners = [(name, name, None, files) for name, files in emulators.items() if name != 'libretro']
    owners += [(f'libretro/{name}', 'libretro', name, files) for name, files in cores.items()]
    owners.append(('retroarch', 'libretro', None, libretro))

    missing: list[str] = []
    composed: list[str] = []
    unchecked: list[str] = []
    checked = 0
    for number, (label, emulator, core, files) in enumerate(sorted(owners, key=lambda owner: owner[0]), 1):
        progress(f'[{number}/{len(owners)}] {label}')
        name = core or ('retroarch' if emulator == 'libretro' else emulator)
        if args.names and name not in args.names:
            continue
        if not args.names and not args.mame and name in MAME:
            continue

        # keys for a core go to the core, the rest of its config to retroarch
        groups: dict[bool, dict[str, str]] = {True: {}, False: {}}
        replaced = replaced_lines(files)
        for path in sorted(files):
            launchers = cores if core else emulators
            untaken = untaken_lines(path, name, {other for other, used in launchers.items() if path in used})
            for key, line, is_core in writes_in(path):
                if (path, line) in replaced or line in untaken:
                    continue
                groups[is_core and core is not None].setdefault(key, f'{path.relative_to(ROOT).as_posix()}:{line}')

        for is_core, keys in groups.items():
            if not keys:
                continue
            if core and is_core:
                texts = sources(core, packages.get(('libretro', core)) or packages.get((core, None), set()))
            elif emulator == 'libretro':
                texts = sources('retroarch', {retroarch})
            else:
                texts = sources(emulator, packages.get((emulator, None), set()))
            target = label if is_core or emulator != 'libretro' else f'{label} (retroarch)'
            if not texts:
                unchecked.append(f'{target}: {len(keys)} keys')
                continue
            for key, where in sorted(keys.items()):
                checked += 1
                result = lookup(key, texts)
                if result == 'missing':
                    missing.append(f'{target}: {key}  ({where})')
                elif result == 'composed':
                    composed.append(f'{target}: {key}  ({where})')

    progress()
    if not checked:
        print('no sources found, so nothing was checked', file=sys.stderr)
        if args.build_dir:
            print(f'expected directories such as <package>-<version> in {args.build_dir}', file=sys.stderr)

    reports = [('missing', missing), ('unchecked', unchecked)]
    if args.composed:
        reports.insert(1, ('composed', composed))
    for title, lines in reports:
        print(f'\n== {title} ({len(lines)}) ==')
        print('\n'.join(lines))
    print(f'\n{checked} keys checked, {len(composed)} composed')

    return 1 if missing or not checked else 0


if __name__ == '__main__':
    sys.exit(main())
