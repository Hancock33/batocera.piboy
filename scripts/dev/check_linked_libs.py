#!/usr/bin/env python3
"""List the libraries built packages link to, next to their dependencies.

    check_linked_libs.py ~/build-dir/batocera.x86_64               all emulators and ports
    check_linked_libs.py ~/build-dir/batocera.x86_64 amiberry raze only these packages
    check_linked_libs.py ~/build-dir/batocera.x86_64 --all         every package in the config
    check_linked_libs.py ~/build-dir/batocera.x86_64 -o libs.txt   write the report to a file

Runs `readelf -d` on every ELF file each package installed (programs, plugins
and libretro cores) and finds which package owns each NEEDED library. Nothing
is built or changed. For each package the report has:

  needed        each library and the package that installs it
  undeclared    packages it links to that are not in its _DEPENDENCIES
  not linked    dependencies that install libraries, none of which it links to
  dlopen?       the same, but a file it installs contains the library's name
  no library    dependencies without a shared library in the target, such as
                header-only or static ones and data
  missing       libraries that are not in the target at all

These are hints, not verdicts: a dependency can be needed only at build time,
or be run as a program. Dependencies are the direct ones for this config, from
`make show-info`; host packages and the toolchain are left out.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

GROUPS = re.compile(r'(^|/)package/batocera/(emulators|ports)/')

NEEDED = re.compile(r'\(NEEDED\).*\[(.+)\]')
SHARED_LIB = re.compile(r'\.so(\.[\w.]+)?$')
SYSTEM_LIB_DIR = re.compile(r'^(usr/)?lib(32|64)?/[^/]+$')
TOOLCHAIN = re.compile(r'^(toolchain.*|skeleton.*|glibc|musl|uclibc|gcc-final)$')


def show_info(output: Path) -> dict[str, dict]:
    """The target packages of this config, from `make show-info`."""
    proc = subprocess.run(['make', '--no-print-directory', '-s', 'show-info'],
                          cwd=output, capture_output=True, encoding='utf-8', errors='replace')
    blob = next((line for line in proc.stdout.splitlines() if line.startswith('{')), None)
    if blob is None:
        sys.exit(f'make show-info failed in {output}:\n{proc.stderr.strip()}')
    return {name: info for name, info in json.loads(blob).items() if info.get('type') == 'target'}


def installed_files(output: Path, packages: dict[str, dict]) -> dict[str, list[str]]:
    """The target files each package installed, for those that have been built."""
    files = {}
    for name, info in packages.items():
        if 'stamp_dir' not in info:
            continue
        file_list = output / info['stamp_dir'] / '.files-list.txt'
        if file_list.is_file():
            lines = file_list.read_text(encoding='utf-8', errors='replace').splitlines()
            files[name] = [line.split(',', 1)[1].removeprefix('./') for line in lines if ',' in line]
    return files


def resolve(target: Path, name: str) -> Path | None:
    """Follow symlinks inside the target, where absolute ones start at its root."""
    path = target / name
    for _ in range(10):
        if not path.is_symlink():
            return path if path.is_file() else None
        link = os.readlink(path)
        path = target / link.lstrip('/') if link.startswith('/') else path.parent / link
    return None


def elf_kind(path: Path | None) -> bytes | None:
    """Word size, byte order and machine of an ELF file, None for anything else."""
    if path is None:
        return None
    try:
        with path.open('rb') as f:
            header = f.read(20)
    except OSError:
        return None
    return header[4:6] + header[18:20] if len(header) == 20 and header.startswith(b'\x7fELF') else None


def needed_libs(readelf: str, path: Path) -> list[str]:
    proc = subprocess.run([readelf, '-dW', str(path)], capture_output=True, encoding='utf-8',
                          errors='replace', env={**os.environ, 'LC_ALL': 'C'})
    if proc.returncode:
        print(f'warning: readelf failed on {path}: {proc.stderr.strip()}', file=sys.stderr)
    return NEEDED.findall(proc.stdout)


class Libraries:
    """Which package installs each shared library of the target."""

    def __init__(self, target: Path, files: dict[str, list[str]]) -> None:
        self.owners: dict[tuple[bytes, str], dict[str, bool]] = defaultdict(dict)
        self.names: dict[str, set[str]] = defaultdict(set)
        self.present: set[tuple[bytes, str]] = set()
        for package, paths in files.items():
            for path in paths:
                if SHARED_LIB.search(path) and (kind := elf_kind(resolve(target, path))):
                    key = kind, path.rsplit('/', 1)[-1]
                    system = bool(SYSTEM_LIB_DIR.match(path))
                    self.owners[key][package] = system or self.owners[key].get(package, False)
                    if system:
                        self.names[package].add(key[1])
        for top, _, names in os.walk(target):
            for name in names:
                if SHARED_LIB.search(name):
                    path = (Path(top) / name).relative_to(target).as_posix()
                    if kind := elf_kind(resolve(target, path)):
                        self.present.add((kind, name))

    def find(self, kind: bytes, name: str, user: str) -> set[str]:
        """Packages that install a library: the user itself, else those in a system directory."""
        owners = self.owners.get((kind, name), {})
        if user in owners:
            return {user}
        return {package for package, system in owners.items() if system} or set(owners)


def real_dependencies(name: str, packages: dict[str, dict]) -> dict[str, set[str]]:
    """Direct target dependencies, each with the packages that stand in for it if it is virtual."""

    def providers(dep: str, seen: frozenset[str] = frozenset()) -> set[str]:
        if dep in seen or not packages[dep].get('virtual'):
            return {dep}
        found = {package for package, info in packages.items() if dep in info.get('provides', [])}
        for sub in packages[dep]['dependencies']:
            if sub in packages and not TOOLCHAIN.match(sub):
                found |= providers(sub, seen | {dep})
        return found or {dep}

    return {dep: providers(dep) for dep in packages[name]['dependencies']
            if dep in packages and not TOOLCHAIN.match(dep)}


def mentions(paths: list[Path], names: set[str]) -> bool:
    """Whether any file contains the name of one of these libraries, whatever its version."""
    stems = {name.split('.so', 1)[0] + '.so' for name in names}
    if not stems:
        return False
    pattern = re.compile(rb'(?<![\w+-])(' + b'|'.join(re.escape(stem.encode()) for stem in sorted(stems)) + rb')\b')
    return any(pattern.search(path.read_bytes()) for path in paths)


def report(name: str, elves: dict[Path, tuple[bytes, list[str]]], packages: dict[str, dict],
           libraries: Libraries) -> tuple[list[str], list[str]]:
    """The report lines of one package, and the kinds of problem it has."""
    wanted = sorted({(lib, kind) for kind, libs in elves.values() for lib in libs})
    deps = real_dependencies(name, packages)
    declared = set().union(*deps.values()) | {name}
    needed, linked, missing, undeclared = [], set(), set(), defaultdict(set)
    for lib, kind in wanted:
        owners = libraries.find(kind, lib, name)
        linked |= owners
        if not owners:
            present = (kind, lib) in libraries.present
            if not present:
                missing.add(lib)
            owners = {'unknown package' if present else 'MISSING'}
        elif not owners & declared and not any(TOOLCHAIN.match(owner) for owner in owners):
            undeclared['/'.join(sorted(owners))].add(lib)
        line = f'    {lib:<34} {"/".join(sorted(owners))}'
        if line not in needed:
            needed.append(line)

    unlinked, dlopened, no_library = [], [], []
    for dep, providers in sorted(deps.items()):
        if providers & linked:
            continue
        names = set().union(*(libraries.names.get(provider, set()) for provider in providers))
        if not names:
            no_library.append(dep)
        elif mentions(list(elves), names):
            dlopened.append(dep)
        else:
            unlinked.append(dep)

    lines = [f'{name}  ({packages[name]["package_dir"]})', f'  files:      {len(elves)} ELF', '  needed:', *needed]
    problems = {
        'undeclared': [f'{owner} ({", ".join(sorted(libs))})' for owner, libs in sorted(undeclared.items())],
        'not linked': unlinked,
        'missing': sorted(missing),
    }
    for title, items in (*problems.items(), ('dlopen?', dlopened), ('no library', no_library)):
        if items:
            lines.append(f'  {title + ":":<11} {", ".join(items)}')
    return lines, [f'{title}: {", ".join(items)}' for title, items in problems.items() if items]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('output', type=Path, help='Buildroot output directory (holds build/ and target/)')
    parser.add_argument('packages', nargs='*', help='packages to check (default: all emulators and ports)')
    parser.add_argument('-a', '--all', action='store_true', help='check every package, not just emulators and ports')
    parser.add_argument('-o', '--report', type=Path, help='write the report here instead of to the terminal')
    parser.add_argument('--readelf', default='readelf', help='readelf program to use')
    args = parser.parse_args()
    if args.all and args.packages:
        parser.error('give either --all or package names, not both')

    output = args.output.expanduser().resolve()
    target = output / 'target'
    if not target.is_dir():
        parser.error(f'{target} does not exist')

    packages = show_info(output)
    if unknown := sorted(set(args.packages) - packages.keys()):
        parser.error(f'not in this config: {", ".join(unknown)}')
    if args.all:
        # Virtual packages install nothing themselves, and the toolchain is not checked.
        chosen = sorted(name for name, info in packages.items()
                        if not info.get('virtual') and not TOOLCHAIN.match(name))
    else:
        chosen = sorted(args.packages or (name for name, info in packages.items()
                                          if GROUPS.search(info['package_dir'])))
    if not chosen:
        sys.exit('No packages to check in this config')

    files = installed_files(output, packages)
    libraries = Libraries(target, files)

    kinds = {}
    for name in chosen:
        paths = {path for file in files.get(name, ()) if (path := resolve(target, file))}
        kinds[name] = {path: kind for path in sorted(paths) if (kind := elf_kind(path))}
    every = [path for found in kinds.values() for path in found]
    with ThreadPoolExecutor() as pool:
        needed = dict(zip(every, pool.map(lambda path: needed_libs(args.readelf, path), every), strict=True))

    body, summary, no_elf = [], [], []
    for name in chosen:
        if name in files and not kinds[name]:
            no_elf.append(name)
        if not kinds[name]:
            continue
        lines, problems = report(name, {path: (kind, needed[path]) for path, kind in kinds[name].items()},
                                 packages, libraries)
        body += [*lines, '']
        summary += [f'  {name}: {"; ".join(problems)}'] if problems else []

    not_built = [name for name in chosen if name not in files]
    body += [f'SUMMARY: {len(chosen)} packages, {len(summary)} to look at', *summary]
    if no_elf:
        body.append(f'No ELF files installed: {", ".join(no_elf)}')
    if not_built:
        body.append(f'Not built, or no file list: {", ".join(not_built)}')

    text = '\n'.join(body) + '\n'
    if args.report:
        args.report.write_text(text, encoding='utf-8')
        print(f'{len(chosen)} packages, {len(summary)} to look at: {args.report}')
    else:
        print(text, end='')
    return 0


if __name__ == '__main__':
    sys.exit(main())
