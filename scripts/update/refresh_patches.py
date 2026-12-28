#!/usr/bin/env python3
"""Refresh package patches against each package's pinned upstream version.

For every directory under package/batocera holding *.patch files, fetch the
files the patches touch from its repository (or a mirror of the tarball site)
at the version in the .mk (submodules are read at the commit it pins), apply the patches in order, and rewrite only those
that needed an offset or fuzz. File order, headers and the presence of
index/diff --git lines are kept. Patches that fail are reported, and the rest
of that package is skipped.

Usage:
    refresh_patches.py                             # every package
    refresh_patches.py --exclude engines,ports     # skip these category dirs
    refresh_patches.py --dir utils                 # only package/batocera/utils
    refresh_patches.py faudio labwc                # only these package dirs

Packages that only exist as an archive are read from it: from the download
directory if a build left it there, else downloaded. The NVIDIA installers are
too large for that, they are skipped unless they are in the download directory
(--dl-dir), and need zstd or xz on PATH.

Progress is shown on stderr when that is a terminal, so stdout can be redirected.

Needs git and GNU patch on PATH. Review fuzzed results before committing:
a fuzzed hunk can land differently from what the patch intended.
"""

from __future__ import annotations

import argparse
import io
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

MIRRORS = {
    'u-boot.osuosl.org': ('u-boot', 'u-boot', 'v{v}'),
    'www.busybox.net': ('vda-linux', 'busybox_mirror', '{u}'),
    'github.com/flatpak/flatpak/releases': ('flatpak', 'flatpak', '{v}'),
}

# Tarball sites whose repository is not on GitHub: read with git instead
GIT_MIRRORS = {
    'dl.winehq.org/mono': ('https://gitlab.winehq.org/mono/mono.git', 'mono-{v}'),
}

# Packages whose build tree differs from the repository, because an extract
# hook unpacks another archive or moves files:
# {package: {build tree prefix: (repository or '' for its own, .mk version variable, prefix there)}}
OVERLAYS = {
    'db9_gpio_rpi': {'': ('', '', 'db9_gpio_rpi/')},
    'gamecon_gpio_rpi': {'': ('', '', 'gamecon_gpio_rpi/')},
    'uboot-anbernic-h700': {
        'tf-a/': ('https://github.com/ARM-software/arm-trusted-firmware.git', 'UBOOT_ANBERNIC_H700_TFA_VERSION', ''),
        'suspend-stub/': ('https://github.com/Jacob-Matthew-Cook/h700-suspend-stub.git', 'UBOOT_ANBERNIC_H700_STUB_VERSION', ''),
    },
}


class Progress:
    """A status line on stderr, only when that is a terminal; results go to stdout above it."""

    def __init__(self, total: int) -> None:
        self.total, self.done, self.width = total, 0, 0
        self.name = ''
        self.enabled = sys.stderr.isatty()

    def __enter__(self) -> Progress:
        return self

    def __exit__(self, *exc: object) -> None:
        self.clear()

    def clear(self) -> None:
        if self.width:
            print('\r' + ' ' * self.width + '\r', end='', file=sys.stderr, flush=True)
            self.width = 0

    def next(self, name: str) -> None:
        """Move on to the next package directory."""
        self.done += 1
        self.name = name
        self.show('')

    def show(self, step: str) -> None:
        if not self.enabled:
            return
        self.clear()
        percent = 100 * (self.done - 1) // self.total
        line = f'[{self.done}/{self.total}] {percent:3}% {self.name}' + (f': {step}' if step else '')
        line = line[: shutil.get_terminal_size().columns - 1]
        print(line, end='', file=sys.stderr, flush=True)
        self.width = len(line)

    def log(self, message: str) -> None:
        self.clear()
        print(message, flush=True)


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
        m = re.match(r'^(?:---|\+\+\+) [^/\s]+/(\S+)', line)  # as patch -p1
        if m and m.group(1) not in out:
            out.append(m.group(1))
    return out


def upstream(pkg_dir: Path, dl_dir: Path) -> tuple[str, str] | Path | str:
    """(repository, ref), an archive (its path, or its URL with ref ''), or why there is neither."""
    mk = next(pkg_dir.glob('*.mk'), None)
    if not mk:
        return 'no .mk'
    v = mk_vars(mk)
    prefix = mk.stem.upper().replace('-', '_')
    ver, site = v.get(f'{prefix}_VERSION', ''), v.get(f'{prefix}_SITE', '')
    if m := re.match(r'\$\(call github,([^,]+),([^,]+),([^)]+)\)', site):
        return f'https://github.com/{m.group(1)}/{m.group(2)}.git', m.group(3)
    if (m := re.match(r'https://github.com/([^/]+)/([^/.]+?)(?:\.git)?/?$', site)) and ver:
        return f'https://github.com/{m.group(1)}/{m.group(2)}.git', ver
    for key, (owner, repo, ref) in MIRRORS.items():
        if key in site:
            return f'https://github.com/{owner}/{repo}.git', ref.format(v=ver, u=ver.replace('.', '_'))
    for key, (url, ref) in GIT_MIRRORS.items():
        if key in site:
            return url, ref.format(v=ver)
    if m := re.match(r'\$\(call gitlab,([^,]+),([^,]+),([^)]+)\)', site):
        return f'https://gitlab.com/{m.group(1)}/{m.group(2)}.git', m.group(3)
    if (m := re.match(r'(https://github\.com/[^/]+/[^/]+)/releases/download/([^/]+)/?$', site)) or (
        m := re.match(r'(https://.+?)/-/archive/([^/]+)/?$', site)
    ):
        return m.group(1) + '.git', m.group(2)
    if ver and (v.get(f'{prefix}_SITE_METHOD') == 'git' or site.endswith('.git')):
        return site, ver
    source = v.get(f'{prefix}_SOURCE', '').replace('$(if $(BR2_x86_64),_64)', '_64')
    if source.endswith(('.run', '.tar.gz', '.tar.xz', '.tar.bz2', '.tgz')):
        local = dl_dir / mk.stem / source
        if local.is_file():
            return local
        if source.endswith('.run'):
            return f'{source} is not in {local.parent}'
        if site.startswith('https://') and '$' not in site:
            return f'{site.rstrip("/")}/{source}', ''
    return f'unsupported site {site}'


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={'User-Agent': 'batocera-refresh-patches'})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


class Repo:
    """One upstream repository at one ref, read file by file."""

    def __init__(self, url: str, ref: str, work: Path) -> None:
        self.url, self.ref, self.work = url, ref, work
        self.raw = self.query = ''
        if m := re.match(r'https://github\.com/([^/]+)/([^/]+?)(?:\.git)?/?$', url):
            self.raw = f'https://raw.githubusercontent.com/{m.group(1)}/{m.group(2)}/{ref}/'
        elif m := re.match(r'https://git\.code\.sf\.net/p/([^/]+)/([^/]+?)/?$', url):
            self.raw = f'https://sourceforge.net/p/{m.group(1)}/{m.group(2)}/ci/{ref}/tree/'
            self.query = '?format=raw'
        self.clone: Path | None = None
        self.modules: dict[str, str] | None = None
        self.children: dict[str, Repo] = {}

    def git(self, *args: str) -> bytes | None:
        """Output of a git command in a blobless clone, or None if it fails."""
        if not self.clone:
            clone = Path(tempfile.mkdtemp(dir=self.work))
            run(['git', 'init', '-q'], clone)
            run(['git', 'remote', 'add', 'origin', self.url], clone)
            run(['git', 'config', 'remote.origin.promisor', 'true'], clone)
            run(['git', 'config', 'remote.origin.partialclonefilter', 'blob:none'], clone)
            run(['git', 'fetch', '-q', '--depth', '1', '--filter=blob:none', 'origin', self.ref], clone)
            run(['git', 'update-ref', 'refs/base', 'FETCH_HEAD^{commit}'], clone)
            self.clone = clone
        r = subprocess.run(['git', *args], cwd=self.clone, capture_output=True)
        return None if r.returncode else r.stdout

    def own(self, path: str) -> bytes | None:
        """A file of this repository itself, or None if it has none there."""
        if not self.raw:
            return self.git('cat-file', 'blob', f'refs/base:{path}')
        try:
            return fetch(self.raw + urllib.parse.quote(path) + self.query)
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None
            raise

    def submodules(self) -> dict[str, str]:
        """{path: url} from .gitmodules."""
        if self.modules is None:
            self.modules = {}
            text = (self.own('.gitmodules') or b'').decode('utf-8', 'replace')
            for section in re.split(r'^\s*\[submodule .*$', text, flags=re.M)[1:]:
                keys = dict(re.findall(r'^\s*(\w+)\s*=\s*(.*?)\s*$', section, re.M))
                if 'path' in keys and 'url' in keys:
                    url = keys['url']
                    if url.startswith(('./', '../')):
                        url = urllib.parse.urljoin(self.url.rstrip('/') + '/', url)
                    self.modules[keys['path']] = url
        return self.modules

    def read(self, path: str) -> bytes | None:
        """A file of this repository or of its submodules, or None."""
        data = self.own(path)
        if data is not None:
            return data
        for sub, url in self.submodules().items():
            if not path.startswith(sub + '/'):
                continue
            if sub not in self.children:
                entry = (self.git('ls-tree', 'refs/base', '--', sub) or b'').decode().split()
                if len(entry) < 3 or entry[1] != 'commit':
                    return None
                self.children[sub] = Repo(url, entry[2], self.work)
            return self.children[sub].read(path[len(sub) + 1:])
        return None


class Archive:
    """An upstream tarball or NVIDIA installer, laid out as the build extracts it."""

    def __init__(self, source: Path | str, wanted: list[str]) -> None:
        self.files: dict[str, bytes] = {}
        name = str(source)
        data = source.read_bytes() if isinstance(source, Path) else fetch(source)
        if name.endswith('.run'):
            self.load_run(data, set(wanted))
            return
        with tarfile.open(fileobj=io.BytesIO(data)) as tar:
            members = {m.name.removeprefix('./'): m for m in tar if m.isfile()}
            # Buildroot drops the first directory; archives without one have an extract command
            tops = {n.split('/', 1)[0] for n in members}
            strip = len(tops) == 1 and all('/' in n for n in members)
            for n, m in members.items():
                path = n.split('/', 1)[1] if strip else n
                if path in wanted and (f := tar.extractfile(m)):
                    self.files[path] = f.read()

    def load_run(self, data: bytes, wanted: set[str]) -> None:
        """Read the tar behind the shell script, without running the script."""
        m = re.search(rb'^skip=(\d+)$', data[:200000], re.M)
        if not m:
            raise RuntimeError('no payload offset in the installer')
        start = 0
        for _ in range(int(m.group(1)) - 1):
            start = data.index(b'\n', start) + 1
        tool = {b'\x28\xb5\x2f\xfd': 'zstd', b'\xfd7zX': 'xz'}.get(data[start : start + 4])
        if not tool or not shutil.which(tool):
            raise RuntimeError(f'cannot unpack the installer, {tool or "a known compression"} not found')
        with tempfile.TemporaryFile() as payload:
            payload.write(memoryview(data)[start:])
            payload.seek(0)
            with subprocess.Popen([tool, '-dc'], stdin=payload, stdout=subprocess.PIPE) as proc:
                with tarfile.open(fileobj=proc.stdout, mode='r|') as tar:
                    for m2 in tar:
                        path = m2.name.removeprefix('./')
                        if m2.isfile() and path in wanted and (f := tar.extractfile(m2)):
                            self.files[path] = f.read()
                            if wanted <= self.files.keys():
                                proc.kill()
                                break

    def read(self, path: str) -> bytes | None:
        return self.files.get(path)


def prepare(tree: Path, source: tuple[str, str] | Path, patches: list[Path], pkg_dir: Path) -> None:
    paths: list[str] = []
    for p in patches:
        paths += [x for x in patched_files(p) if x not in paths]
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as clones:
        main_repo: Repo | Archive
        if isinstance(source, Path):
            main_repo = Archive(source, paths)
        elif not source[1]:
            main_repo = Archive(source[0], paths)
        else:
            main_repo = Repo(*source, Path(clones))
        overlays = []
        for prefix, (url, var, there) in OVERLAYS.get(pkg_dir.name, {}).items():
            ref = mk_vars(next(pkg_dir.glob('*.mk')))[var] if var else ''
            overlays.append((prefix, Repo(url, ref, Path(clones)) if url else main_repo, there))
        for p in paths:
            data = None
            for prefix, repo, there in overlays:
                if p.startswith(prefix):
                    data = repo.read(there + p[len(prefix):])
                    break
            if data is None:
                data = main_repo.read(p)
            if data is None:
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
    header = re.sub(r'^diff (?!--git ).*\n', '', header, flags=re.M)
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
    parser.add_argument('--dl-dir', type=Path, help='download directory of the builds (default: dl in the root)')
    args = parser.parse_args()

    for k in ('NAME', 'EMAIL'):
        os.environ.setdefault(f'GIT_AUTHOR_{k}', 'refresh' if k == 'NAME' else 'refresh@localhost')
        os.environ.setdefault(f'GIT_COMMITTER_{k}', os.environ[f'GIT_AUTHOR_{k}'])

    base = args.root / 'package' / 'batocera' / args.dir
    if not base.is_dir():
        parser.error(f'no such directory: {base}')
    excluded = [f'/{e}/' for e in args.exclude.split(',') if e]
    dirs = sorted({p.parent for p in base.rglob('*.patch') if not any(e in p.as_posix() for e in excluded)})

    todo = [(d, d if any(d.glob('*.mk')) else d.parent) for d in dirs]
    if args.packages:
        todo = [(d, pkg_dir) for d, pkg_dir in todo if pkg_dir.name in args.packages]

    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as work, Progress(len(todo)) as progress:
        for d, pkg_dir in todo:
            rel = d.relative_to(args.root).as_posix()
            progress.next(d.relative_to(args.root / 'package' / 'batocera').as_posix())
            source = upstream(pkg_dir, args.dl_dir or args.root / 'dl')
            if isinstance(source, str):
                progress.log(f'SKIP      {rel}: {source}')
                continue
            tree = Path(work) / rel.replace('/', '_')
            tree.mkdir(parents=True)
            patches = []
            for p in sorted(d.glob('*.patch')):
                if not p.is_symlink():
                    patches.append(p)
                elif not p.exists():
                    progress.log(f'BROKEN    {p.relative_to(args.root).as_posix()}: dangling link to {os.readlink(p)}')
            if not patches:
                continue
            progress.show('fetching sources')
            try:
                prepare(tree, source, patches, pkg_dir)
            except (OSError, RuntimeError, ValueError, tarfile.TarError) as e:
                progress.log(f'ERROR     {rel}: cannot fetch sources: {str(e).strip()[:300]}')
                continue
            for i, p in enumerate(patches, 1):
                progress.show(f'patch {i}/{len(patches)} {p.name}')
                res = refresh(p, tree)
                if res:
                    detail = f' -- {res}' if res.startswith('FAILED') else ''
                    progress.log(f'{res.split(":")[0]:9} {p.relative_to(args.root).as_posix()}{detail}')
                    if res.startswith('FAILED'):
                        break
            shutil.rmtree(tree, ignore_errors=True)


if __name__ == '__main__':
    main()
