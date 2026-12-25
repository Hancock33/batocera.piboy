"""Write the index of Xbox Live files that Xenia Edge builds in.

Usage: make-index.py <archive folder> <commit> <output>

The archive has a log for each title, listing its files as Xbox Live did. The
format is the one LiveFiles::Parse reads in xenia/kernel/xam/live_storage.cc.
"""

import json
import re
import sys
from datetime import UTC, datetime
from pathlib import Path

URL = 'https://raw.githubusercontent.com/AdrianCassar/TitleManagedStorageArchiveXbox360'


def find(pattern: str, text: str) -> re.Match[str]:
    match = re.search(pattern, text, re.MULTILINE)
    if not match:
        raise ValueError(f'{pattern} not found in: {text[:200]}')
    return match


def read_date(name: str, entry: str) -> int:
    """Return a date as a Windows FILETIME. Some logs only have it in words."""
    date, exact = find(rf'^ *{name}: (\d+/\d+/\d+ - \d+:\d+:\d+)(?: \(0x([0-9A-F]{{16}})\))?', entry).groups()
    if exact:
        return int(exact, 16)
    seconds = int(datetime.strptime(date, '%d/%m/%Y - %H:%M:%S').replace(tzinfo=UTC).timestamp())
    return (seconds + 11644473600) * 10000000


def read_file(entry: str) -> dict[str, str | int]:
    return {
        'name': find(r'\A//title\.([0-9a-f]{8})/t:\1/(.+)$', entry)[2],
        'size': int(find(r'^ *StorageSize: (\d+) bytes', entry)[1]),
        'created': read_date('Created', entry),
        'modified': read_date('Modified', entry),
        'sha1': find(r'^ *SHA1: ([0-9A-F]{40})$', entry)[1],
    }


archive, commit, output = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
titles = {}
for log in sorted((archive / '$Logs').glob('*.log')):
    text = log.read_text(encoding='utf-8')
    entries = re.split(r'^File\[\d+\]: ', text, flags=re.MULTILINE)[1:]
    # skip files the archive does not have
    files = [file for file in map(read_file, entries) if (archive / log.stem / file['name']).is_file()]
    if files:
        major, minor, build, qfe = map(int, find(r'^Version: (\d+)\.(\d+)\.(\d+)\.(\d+)$', text).groups())
        titles[log.stem] = {'version': major << 28 | minor << 24 | build << 8 | qfe, 'files': files}

if not titles:
    sys.exit('no files found, the archive layout may have changed')
output.write_text(json.dumps({'url': f'{URL}/{commit}/', 'titles': titles}), encoding='utf-8')
