#!/usr/bin/env python3
"""Populate the CPMUtil dependencies of eden and its forks from cpmfile.json.

Usage: fetch_cpm_subprojects.py <source-dir> <cache-dir> <name>...

Versions, URLs and hashes are read from <source-dir>/cpmfile.json, so a version
bump needs no changes here. Archives are cached in <cache-dir> and copied to where
CPMUtil saves its own downloads. CMake does not download a file that is already
there with the right hash, and CPMUtil still unpacks and patches it.

A dependency that is not named is still downloaded by CMake.
"""

from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path


def has_hash(path: Path, sha512: str) -> bool:
    return path.is_file() and hashlib.sha512(path.read_bytes()).hexdigest() == sha512.lower()


def get_url(entry: dict[str, str]) -> str:
    """Do the same as parse_object and get_package_url in CPMUtil.cmake."""
    if url := entry.get('url'):
        return url
    numeric_version = entry.get('numeric_version', '')
    version = entry['version'].replace('%NUMERIC_VERSION%', numeric_version)
    url = f'https://{entry.get("git_host", "github.com")}/{entry["repo"]}'
    if artifact := entry.get('artifact'):
        artifact = artifact.replace('%NUMERIC_VERSION%', numeric_version).replace('%VERSION%', version)
        return f'{url}/releases/download/{version}/{artifact}'
    return f'{url}/archive/{version}.tar.gz'


def fetch(name: str, url: str, sha512: str, archive: Path) -> None:
    if has_hash(archive, sha512):
        return
    print(f'>>> subprojects: downloading {url}', flush=True)
    temp = archive.with_name(f'{archive.name}.tmp')
    curl = ['curl', '-fsSL', '--retry', '3', '--connect-timeout', '30', '-o', str(temp), url]
    if subprocess.run(curl, check=False).returncode != 0:
        temp.unlink(missing_ok=True)
        sys.exit(f'ERROR: {name}: unable to download {url}')
    if not has_hash(temp, sha512):
        temp.unlink()
        sys.exit(f'ERROR: {name}: sha512 mismatch for {url}')
    temp.replace(archive)


def main() -> None:
    if len(sys.argv) < 4:
        sys.exit(f'usage: {sys.argv[0]} <source-dir> <cache-dir> <name>...')
    source_dir, cache_dir = Path(sys.argv[1]), Path(sys.argv[2])
    cpmfile = json.loads((source_dir / 'cpmfile.json').read_text(encoding='utf-8'))
    cache_dir.mkdir(parents=True, exist_ok=True)

    for name in sys.argv[3:]:
        if name not in cpmfile:
            print(f'WARNING: {name} is no longer in cpmfile.json, remove it from the .mk file', file=sys.stderr)
            continue
        entry = cpmfile[name]
        if 'hash' not in entry:
            sys.exit(f'ERROR: {name}: no hash in cpmfile.json, prebuilt packages are not supported')
        url = get_url(entry)
        filename = url.rsplit('/', 1)[-1]
        archive = cache_dir / f'{name}-{filename}'
        fetch(name, url, entry['hash'], archive)

        target = source_dir / '.cache' / 'cpm' / entry.get('package', name).lower() / filename
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(archive, target)


if __name__ == '__main__':
    main()
