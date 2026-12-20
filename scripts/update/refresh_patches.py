#!/usr/bin/env python3
"""Refresh package patches against each package's pinned upstream version.

For every directory under package/batocera holding *.patch files, fetch the
files the patches touch from GitHub (or a GitHub mirror of the tarball site)
at the version in the .mk, apply the patches in order, and rewrite only those
that needed an offset or fuzz. File order, headers and the presence of
index/diff --git lines are kept. Patches that fail are reported, and the rest
of that package is skipped.

Usage:
    refresh_patches.py                             # every package
    refresh_patches.py --exclude engines,ports     # skip these category dirs
    refresh_patches.py --dir utils                 # only package/batocera/utils
    refresh_patches.py faudio labwc                # only these package dirs

Needs git and GNU patch on PATH. Review fuzzed results before committing:
a fuzzed hunk can land differently from what the patch intended.
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import tempfile
import urllib.request
from pathlib import Path

MIRRORS = {
    'u-boot.osuosl.org': ('u-boot', 'u-boot', 'v{v}'),
    'www.busybox.net': ('mirror', 'busybox', '{u}'),
    'github.com/flatpak/flatpak/releases': ('flatpak', 'flatpak', '{v}'),
    'dl.winehq.org/mono': ('mono', 'mono', 'mono-{v}'),
}


def run(cmd: list[str], cwd: Path, check: bool = True) -> subprocess.CompletedProcess[str]:
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, encoding='utf-8', errors='replace')
    if check and r.returncode:
        raise RuntimeError(f'{cmd}: {r.stdout}{r.stderr}')
    return r


def mk_vars(mk: Path) -> dict[str, str]:
    raw: dict[str, str] = {}
    for line in mk.read_text(encoding='utf-8', errors='replace').splitlines():
        m = re.match(r'^([A-Z0-9_]+)\s*[:?]?=\s*(.*)$', line)
        if m and m.group(1) not in raw:
            raw[m.group(1)] = m.group(2).strip().strip('"')

    def expand(s: str, depth: int = 0) -> str:
        if depth > 8:
            return s
        return re.sub(r'\$\(([A-Z0-9_]+)\)', lambda m: expand(raw.get(m.group(1), ''), depth + 1), s)

    return {k: expand(v) for k, v in raw.items()}


def patched_files(patch: Path) -> list[str]:
    out: list[str] = []
    for line in patch.read_text(encoding='utf-8', errors='replace').splitlines():
        m = re.match(r'^(---|\+\+\+) (?:a/|b/)?(\S+)', line)
        if m and m.group(2) != '/dev/null' and m.group(2) not in out:
            out.append(m.group(2))
    return out


def upstream(pkg_dir: Path) -> tuple[str, str, str] | str:
    mk = next(pkg_dir.glob('*.mk'), None)
    if not mk:
        return 'no .mk'
    v = mk_vars(mk)
    prefix = mk.stem.upper().replace('-', '_')
    ver, site = v.get(f'{prefix}_VERSION', ''), v.get(f'{prefix}_SITE', '')
    if m := re.match(r'\$\(call github,([^,]+),([^,]+),([^)]+)\)', site):
        return m.group(1), m.group(2), m.group(3)
    if (m := re.match(r'https://github.com/([^/]+)/([^/.]+?)(?:\.git)?/?$', site)) and ver:
        return m.group(1), m.group(2), ver
    for key, (owner, repo, ref) in MIRRORS.items():
        if key in site:
            return owner, repo, ref.format(v=ver, u=ver.replace('.', '_'))
    return f'unsupported site {site}'


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={'User-Agent': 'batocera-refresh-patches'})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


def prepare(tree: Path, source: tuple[str, str, str], patches: list[Path]) -> None:
    owner, repo, ref = source
    paths: list[str] = []
    for p in patches:
        paths += [x for x in patched_files(p) if x not in paths]
    for p in paths:
        try:
            data = fetch(f'https://raw.githubusercontent.com/{owner}/{repo}/{ref}/{p}')
        except OSError:
            continue  # created by a patch, or not in the repo
        f = tree / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(data)
    run(['git', 'init', '-q'], tree)
    run(['git', 'add', '-A'], tree)
    run(['git', 'commit', '-qm', 'base', '--allow-empty'], tree)


def refresh(patch: Path, tree: Path) -> str | None:
    orig = patch.read_text(encoding='utf-8', errors='replace')
    r = run(['patch', '-p1', '--no-backup-if-mismatch', '-F3', '-i', str(patch)], tree, check=False)
    if r.returncode:
        return 'FAILED: ' + (r.stdout + r.stderr).strip().replace('\n', ' | ')[:300]
    run(['git', 'add', '-A'], tree)
    if not re.search(r'offset|fuzz', r.stdout):
        run(['git', 'commit', '-qm', 'x', '--allow-empty'], tree)
        return None
    order = tree / '.git' / 'order'
    order.write_text('\n'.join(patched_files(patch)) + '\n', newline='\n')
    diff = run(['git', 'diff', '--cached', '--no-color', '--no-renames', '-O', str(order)], tree).stdout
    run(['git', 'commit', '-qm', 'x'], tree)

    start = re.search(r'^(diff --git |--- )', orig, re.M)
    header = orig[: start.start()] if start else ''
    if not re.search(r'^index ', orig, re.M):
        diff = re.sub(r'^index .*\n', '', diff, flags=re.M)
    if not re.search(r'^diff --git ', orig, re.M):
        diff = re.sub(r'^diff --git .*\n', '', diff, flags=re.M)
    tail = re.search(r'^-- \n.*\Z', orig, re.M | re.S)
    new = header + diff + (tail.group(0) if tail else '')
    if new == orig:
        return None
    patch.write_text(new, encoding='utf-8', newline='\n')
    return 'refreshed'


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('packages', nargs='*', help='only these package directory names')
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--dir', default='', help='only this directory under package/batocera, e.g. ports or emulators/mame')
    parser.add_argument('--exclude', default='', help='comma-separated category dirs to skip, e.g. engines,emulators,ports')
    args = parser.parse_args()

    for k in ('NAME', 'EMAIL'):
        os.environ.setdefault(f'GIT_AUTHOR_{k}', 'refresh' if k == 'NAME' else 'refresh@localhost')
        os.environ.setdefault(f'GIT_COMMITTER_{k}', os.environ[f'GIT_AUTHOR_{k}'])

    base = args.root / 'package' / 'batocera' / args.dir
    if not base.is_dir():
        parser.error(f'no such directory: {base}')
    excluded = [f'/{e}/' for e in args.exclude.split(',') if e]
    dirs = sorted({p.parent for p in base.rglob('*.patch') if not any(e in p.as_posix() for e in excluded)})

    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as work:
        for d in dirs:
            pkg_dir = d if any(d.glob('*.mk')) else d.parent
            if args.packages and pkg_dir.name not in args.packages:
                continue
            rel = d.relative_to(args.root).as_posix()
            source = upstream(pkg_dir)
            if isinstance(source, str):
                print(f'SKIP      {rel}: {source}')
                continue
            tree = Path(work) / rel.replace('/', '_')
            tree.mkdir(parents=True)
            patches = []
            for p in sorted(d.glob('*.patch')):
                if not p.is_symlink():
                    patches.append(p)
                elif not p.exists():
                    print(f'BROKEN    {p.relative_to(args.root).as_posix()}: dangling link to {os.readlink(p)}')
            if not patches:
                continue
            prepare(tree, source, patches)
            for p in patches:
                res = refresh(p, tree)
                if res:
                    print(f'{res.split(":")[0]:9} {p.relative_to(args.root).as_posix()}', end='')
                    print(f' -- {res}' if res.startswith('FAILED') else '')
                    if res.startswith('FAILED'):
                        break
            shutil.rmtree(tree, ignore_errors=True)


if __name__ == '__main__':
    main()
