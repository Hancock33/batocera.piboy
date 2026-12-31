"""Check a BIOS folder against the list in batocera-systems.

Reads the `systems` table straight from batocera-systems, without running it,
so it works off the device. Paths in the table start with `bios/`; that part
is replaced by the folder given on the command line.

Statuses:
  OK          present, and the MD5 matches (or none is listed)
  MISSING     the file, or the file inside the zip, isn't there
  BAD MD5     present, but not a known dump
  BAD ZIP     the zip can't be opened

With --copy-from, missing files are looked for in another folder (searched
recursively, inside zips too) and copied into place first. A file is matched
by MD5, or by name when batocera-systems lists no MD5 for it. Files inside
zips are added to the zip, which is created if needed. Only the files that are
needed are searched for, likely names first, and the search stops once they
are all found.

MD5s are remembered between runs (see --cache), so files that haven't changed
aren't read again.
"""

from __future__ import annotations

import argparse
import ast
import hashlib
import json
import os
import sys
import tempfile
import zipfile
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
from fnmatch import fnmatch
from pathlib import Path

DEFAULT_SYSTEMS = Path(__file__).resolve().parent / '../../../core/batocera-scripts/scripts/batocera-systems'
DEFAULT_CACHE = Path.home() / '.cache' / 'batocera-check-bios.json'

OK = 'OK'
MISSING = 'MISSING'
BAD_MD5 = 'BAD MD5'
BAD_ZIP = 'BAD ZIP'

# (file on disk, member inside it or None)
Source = tuple[Path, 'str | None']


def load_systems(path: Path) -> dict:
    tree = ast.parse(path.read_text(encoding='utf-8'), str(path))
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == 'systems' for t in node.targets):
            return ast.literal_eval(node.value)
    raise SystemExit(f'{path}: no `systems` table found')


def expected_md5s(entry: dict) -> list[str]:
    md5 = entry['md5']
    md5s = list(md5) if isinstance(md5, list) else [md5]
    if 'altmd5' in entry:
        md5s.append(entry['altmd5'])
    return [m.lower() for m in md5s if m]


def is_zip_marker(entry: dict, entries: list[dict]) -> bool:
    # an entry for the zip itself with no MD5 only says the zip must exist,
    # which its zipped entries already check
    return (
        entry['file'].lower().endswith('.zip')
        and 'zippedFile' not in entry
        and not expected_md5s(entry)
        and any(e['file'] == entry['file'] and 'zippedFile' in e for e in entries)
    )


def md5_of(stream, blocksize: int = 1 << 20) -> str:
    digest = hashlib.md5()
    while block := stream.read(blocksize):
        digest.update(block)
    return digest.hexdigest()


def describe(entry: dict) -> str:
    return entry['file'] + (f' : {entry["zippedFile"]}' if 'zippedFile' in entry else '')


def entry_key(entry: dict) -> tuple[str, str | None]:
    return entry['file'], entry.get('zippedFile')


class HashCache:
    """MD5s kept between runs.

    A file is keyed by its path and trusted while its size and modification time
    are unchanged; a file inside a zip by the zip's path and its own name, and
    trusted while its size and CRC are unchanged.
    """

    VERSION = 1

    def __init__(self, path: Path | None) -> None:
        self.path = path
        self.entries: dict[str, list] = {}
        self.dirty = False
        if path is not None and path.is_file():
            try:
                data = json.loads(path.read_text(encoding='utf-8'))
                if data.get('version') == self.VERSION:
                    self.entries = data['entries']
            except (OSError, ValueError, KeyError):
                pass

    def _lookup(self, key: str, stamp: list, compute) -> str:
        hit = self.entries.get(key)
        if hit is not None and hit[:-1] == stamp:
            return hit[-1]
        md5 = compute()
        self.entries[key] = [*stamp, md5]
        self.dirty = True
        return md5

    def file_md5(self, path: Path) -> str:
        st = path.stat()

        def compute() -> str:
            with path.open('rb') as f:
                return md5_of(f)

        return self._lookup(os.path.abspath(path), [st.st_size, st.st_mtime_ns], compute)

    def member_md5(self, archive: zipfile.ZipFile, path: Path, info: zipfile.ZipInfo) -> str:
        def compute() -> str:
            with archive.open(info) as member:
                return md5_of(member)

        return self._lookup(f'{os.path.abspath(path)}::{info.filename}', [info.file_size, info.CRC], compute)

    def save(self) -> None:
        if self.path is None or not self.dirty:
            return
        self.path.parent.mkdir(parents=True, exist_ok=True)
        tmp = self.path.with_name(self.path.name + '.tmp')
        tmp.write_text(json.dumps({'version': self.VERSION, 'entries': self.entries}), encoding='utf-8')
        tmp.replace(self.path)


class Checker:
    def __init__(self, bios_dir: Path, cache: HashCache) -> None:
        self.bios_dir = bios_dir
        self.cache = cache

    def resolve(self, file: str) -> Path:
        relative = file[len('bios/'):] if file.startswith('bios/') else file
        return self.bios_dir / relative

    def any_file(self, pattern: str) -> bool:
        # wildcards are allowed in the file name, which is matched case-insensitively
        path = self.resolve(pattern)
        return path.parent.is_dir() and any(
            fnmatch(p.name.lower(), path.name.lower()) and p.is_file() for p in path.parent.iterdir()
        )

    def check(self, entry: dict) -> tuple[str, str | None]:
        """Return (status, actual md5 when it didn't match)."""
        if 'anyOf' in entry:
            return (OK if any(map(self.any_file, entry['anyOf'])) else MISSING), None

        path = self.resolve(entry['file'])
        if not path.is_file():
            return MISSING, None

        expected = expected_md5s(entry)

        if 'zippedFile' in entry:
            try:
                with zipfile.ZipFile(path) as archive:
                    name = find_member(archive, entry['zippedFile'])
                    if name is None:
                        return MISSING, None
                    if not expected:
                        return OK, None
                    actual = self.cache.member_md5(archive, path, archive.getinfo(name))
            except (zipfile.BadZipFile, OSError):
                return BAD_ZIP, None
        else:
            if not expected:
                return OK, None
            actual = self.cache.file_md5(path)

        return (OK, None) if actual in expected else (BAD_MD5, actual)


def find_member(archive: zipfile.ZipFile, name: str) -> str | None:
    # batocera-systems matches names inside zips case-insensitively
    wanted = name.casefold()
    return next((n for n in archive.namelist() if n.casefold() == wanted), None)


def basename(name: str) -> str:
    return name.rsplit('/', 1)[-1].casefold()


def find_sources(root: Path, needed: list[dict], cache: HashCache, max_size: int, jobs: int) -> dict[tuple, Source]:
    """Find a source under root for each needed entry, hashing as little as possible."""
    found: dict[tuple, Source] = {}
    keys_by_md5: dict[str, list[tuple]] = {}
    keys_by_name: dict[str, list[tuple]] = {}
    likely_names: set[str] = set()
    want_whole_zips = False

    for entry in needed:
        key = entry_key(entry)
        name = basename(entry.get('zippedFile') or entry['file'])
        md5s = expected_md5s(entry)
        if md5s:
            for md5 in md5s:
                keys_by_md5.setdefault(md5, []).append(key)
            likely_names.add(name)
            want_whole_zips |= 'zippedFile' not in entry and name.endswith('.zip')
        else:
            keys_by_name.setdefault(name, []).append(key)

    def claim_by_name(name: str, source: Source) -> None:
        for key in keys_by_name.pop(basename(name), []):
            found.setdefault(key, source)

    # list what there is: cheap, and enough to settle entries matched by name
    units: list[tuple[bool, int, Path, list[zipfile.ZipInfo] | None]] = []
    for dirpath, _, filenames in os.walk(root):
        for filename in filenames:
            path = Path(dirpath) / filename
            try:
                size = path.stat().st_size
            except OSError:
                continue
            if size > max_size:
                continue
            claim_by_name(filename, (path, None))
            is_zip = filename.lower().endswith('.zip')
            if not is_zip or want_whole_zips:
                units.append((basename(filename) not in likely_names, size, path, None))
            if is_zip:
                try:
                    with zipfile.ZipFile(path) as archive:
                        members = [i for i in archive.infolist() if not i.is_dir() and i.file_size <= max_size]
                except (zipfile.BadZipFile, OSError):
                    continue
                for info in members:
                    claim_by_name(info.filename, (path, info.filename))
                if members:
                    likely = any(basename(i.filename) in likely_names for i in members)
                    units.append((not likely, sum(i.file_size for i in members), path, members))

    waiting = {key for keys in keys_by_md5.values() for key in keys}
    if not waiting:
        return found

    def hash_unit(unit: tuple) -> list[tuple[str, Source]]:
        _, _, path, members = unit
        try:
            if members is None:
                return [(cache.file_md5(path), (path, None))]
            with zipfile.ZipFile(path) as archive:
                return [(cache.member_md5(archive, path, info), (path, info.filename)) for info in members]
        except (zipfile.BadZipFile, OSError):
            return []

    # likely names first, then smallest first: BIOS files are small
    queue = iter(sorted(units, key=lambda u: (u[0], u[1])))
    with ThreadPoolExecutor(jobs) as pool:
        running = set()
        while True:
            while len(running) < jobs * 2 and (unit := next(queue, None)) is not None:
                running.add(pool.submit(hash_unit, unit))
            if not running or not waiting:
                break
            done, running = wait(running, return_when=FIRST_COMPLETED)
            for future in done:
                for md5, source in future.result():
                    for key in keys_by_md5.get(md5, []):
                        if key in waiting:
                            found[key] = source
                            waiting.discard(key)
        for future in running:
            future.cancel()
    return found


def read_source(source: Source) -> bytes:
    path, member = source
    if member is None:
        return path.read_bytes()
    with zipfile.ZipFile(path) as archive:
        return archive.read(member)


def source_label(source: Source) -> str:
    path, member = source
    return str(path) + (f' : {member}' if member else '')


def set_aside(path: Path) -> Path:
    """Rename a file out of the way as <name>.bad, <name>.bad1, ..."""
    for n in range(1000):
        backup = path.with_name(f'{path.name}.bad{n or ""}')
        if not backup.exists():
            path.rename(backup)
            return backup
    raise SystemExit(f'{path}: too many .bad copies already')


def put_file(target: Path, data: bytes) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)


def put_member(target: Path, member: str, data: bytes) -> None:
    """Add member to the zip at target, replacing any copy of it already there."""
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists():
        with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as archive:
            archive.writestr(member, data)
        return

    with zipfile.ZipFile(target) as archive:
        existing = find_member(archive, member)
    if existing is None:
        with zipfile.ZipFile(target, 'a', zipfile.ZIP_DEFLATED) as archive:
            archive.writestr(member, data)
        return

    # zipfile can't replace a member in place: write a new zip without it
    fd, tmp_name = tempfile.mkstemp(dir=target.parent, suffix='.zip')
    os.close(fd)
    tmp = Path(tmp_name)
    try:
        with zipfile.ZipFile(target) as old, zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as new:
            for info in old.infolist():
                if info.filename != existing:
                    new.writestr(info, old.read(info))
            new.writestr(member, data)
        set_aside(target)
        tmp.replace(target)
    finally:
        tmp.unlink(missing_ok=True)


def wants_copy(status: str, replace_bad: bool) -> bool:
    return status == MISSING or (status != OK and replace_bad)


def copy_missing(entries: list[dict], checker: Checker, source_dir: Path, max_size: int, jobs: int,
                 replace_bad: bool, dry_run: bool) -> int:
    needed: dict[tuple, dict] = {}
    for entry in entries:
        if entry_key(entry) not in needed and wants_copy(checker.check(entry)[0], replace_bad):
            needed[entry_key(entry)] = entry
    if not needed:
        return 0

    print(f'Searching {source_dir} for {len(needed)} file(s) ...')
    sources = find_sources(source_dir, list(needed.values()), checker.cache, max_size, jobs)

    copied = 0
    for key, entry in needed.items():
        source = sources.get(key)
        if source is None:
            continue
        # check again: an earlier copy may already have filled this one
        status, _ = checker.check(entry)
        if not wants_copy(status, replace_bad):
            continue

        target = checker.resolve(entry['file'])
        action = 'would copy' if dry_run else 'copied'
        print(f'  {action} {source_label(source)} -> {describe(entry)}')
        copied += 1
        if dry_run:
            continue

        data = read_source(source)
        if status == BAD_ZIP:
            print(f'    set aside unreadable zip as {set_aside(target).name}')
        if 'zippedFile' in entry:
            put_member(target, entry['zippedFile'], data)
        else:
            if status == BAD_MD5:
                print(f'    set aside bad dump as {set_aside(target).name}')
            put_file(target, data)
    return copied


def main() -> int:
    parser = argparse.ArgumentParser(description='Check a BIOS folder against batocera-systems.')
    parser.add_argument('bios_dir', type=Path, help='the BIOS folder (what is /userdata/bios on Batocera)')
    parser.add_argument('--systems-file', type=Path, default=DEFAULT_SYSTEMS, help='path to batocera-systems')
    parser.add_argument('-s', '--system', action='append', help='only check this system (repeatable)')
    parser.add_argument('-a', '--all', action='store_true', help='list files that are OK too')
    parser.add_argument('--present-only', action='store_true',
                        help='skip systems with none of their files present')
    parser.add_argument('-c', '--copy-from', type=Path, metavar='DIR',
                        help='copy missing files from this folder (searched recursively, zips included)')
    parser.add_argument('--replace-bad', action='store_true',
                        help='with --copy-from, also replace bad dumps and unreadable zips '
                             '(the old file is kept as <name>.bad)')
    parser.add_argument('-n', '--dry-run', action='store_true', help='with --copy-from, only show what would be copied')
    parser.add_argument('--max-size', type=int, default=512, metavar='MB',
                        help='with --copy-from, ignore source files larger than this (default 512)')
    parser.add_argument('-j', '--jobs', type=int, default=min(8, os.cpu_count() or 1),
                        help='files to hash at once (default: CPU count, at most 8)')
    parser.add_argument('--cache', type=Path, default=DEFAULT_CACHE,
                        help=f'where to keep MD5s between runs (default {DEFAULT_CACHE})')
    parser.add_argument('--no-cache', action='store_true', help="don't read or write the MD5 cache")
    args = parser.parse_args()

    if not args.bios_dir.is_dir():
        parser.error(f'{args.bios_dir} is not a folder')
    if args.copy_from is not None and not args.copy_from.is_dir():
        parser.error(f'{args.copy_from} is not a folder')
    if (args.replace_bad or args.dry_run) and args.copy_from is None:
        parser.error('--replace-bad and --dry-run need --copy-from')

    systems = load_systems(args.systems_file)
    if args.system:
        unknown = sorted(set(args.system) - systems.keys())
        if unknown:
            parser.error(f'unknown system(s): {", ".join(unknown)}')
        systems = {key: systems[key] for key in args.system}

    cache = HashCache(None if args.no_cache else args.cache)
    checker = Checker(args.bios_dir, cache)
    entries = {
        key: [e for e in system['biosFiles'] if not is_zip_marker(e, system['biosFiles'])]
        for key, system in systems.items()
    }

    if args.copy_from is not None:
        try:
            copied = copy_missing([e for key in sorted(entries) for e in entries[key]], checker, args.copy_from,
                                  args.max_size * 1024 * 1024, max(1, args.jobs), args.replace_bad, args.dry_run)
        finally:
            cache.save()
        print(f'{"Would copy" if args.dry_run else "Copied"} {copied} file(s)\n')

    totals = {OK: 0, MISSING: 0, BAD_MD5: 0, BAD_ZIP: 0}
    for key in sorted(systems):
        results = [(entry, *checker.check(entry)) for entry in entries[key]]

        if args.present_only and all(status == MISSING for _, status, _ in results):
            continue
        for _, status, _ in results:
            totals[status] += 1

        shown = [r for r in results if args.all or r[1] != OK]
        if not shown:
            continue
        print(f'> {key} ({systems[key]["name"]})')
        for entry, status, actual in shown:
            detail = ''
            if status == BAD_MD5:
                detail = f'  (got {actual}, expected {" or ".join(expected_md5s(entry))})'
            print(f'  {status:<8} {describe(entry)}{detail}')

    cache.save()
    print()
    print(' '.join(f'{status}: {count}' for status, count in totals.items()))
    return 1 if totals[MISSING] or totals[BAD_MD5] or totals[BAD_ZIP] else 0


if __name__ == '__main__':
    sys.exit(main())
