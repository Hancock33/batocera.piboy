#!/usr/bin/env python3
"""Merge batocera-es-system.pot into every locale and machine-translate missing strings.

Requires: pip install polib deep-translator

Engines: mymemory (default, free, ~5000 words a day, more with --email), google (free,
often blocked), deepl and libre (need --api-key or DEEPL_API_KEY / LIBRE_API_KEY).
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import polib
import requests
from deep_translator import GoogleTranslator, LibreTranslator, MyMemoryTranslator
from deep_translator.exceptions import TooManyRequests

LOCALES_DIR = Path(__file__).resolve().parents[2] / 'package/batocera/emulationstation/batocera-es-system/locales'
POT_NAME = 'batocera-es-system.pot'
PO_NAME = 'batocera-es-system.po'

# locale folder -> Google Translate language code
LANG_MAP = {
    'ar': 'ar',
    'ca': 'ca',
    'cs_CZ': 'cs',
    'de': 'de',
    'en_GB': None,  # source language, nothing to translate
    'es': 'es',
    'es_MX': 'es',
    'eu_ES': 'eu',
    'fi_FI': 'fi',
    'fr': 'fr',
    'gl_ES': 'gl',
    'hu': 'hu',
    'id_ID': 'id',
    'it': 'it',
    'ja_JP': 'ja',
    'ko': 'ko',
    'nb_NO': 'no',
    'nl': 'nl',
    'pl': 'pl',
    'pt_BR': 'pt',
    'pt_PT': 'pt',
    'ro_RO': 'ro',
    'ru_RU': 'ru',
    'sk_SK': 'sk',
    'sv_SE': 'sv',
    'tr': 'tr',
    'uk_UA': 'uk',
    'vi_VN': 'vi',
    'zh_CN': 'zh-CN',
    'zh_TW': 'zh-TW',
}

FORMAT_RE = re.compile(r'%[-+ #0]*\d*(?:\.\d+)?[sdifuxXc%]|\{[^}]*\}')
NUMBER_RE = re.compile(r'[-+]?\d+')
# minimum gap between requests across all jobs (Google allows 5 a second per IP)
REQUEST_DELAY = 0.3
_rate_lock = threading.Lock()
_next_request = 0.0
# give up on a locale after this many strings fail in a row (blocked or out of quota)
MAX_FAILURES = 5

Key = tuple[str | None, str]


def load_blacklist() -> set[str]:
    path = LOCALES_DIR / 'blacklisted-words.txt'
    if not path.exists():
        return set()
    return {line.strip() for line in path.read_text(encoding='utf-8').splitlines() if line.strip()}


def needs_translation(text: str, blacklist: set[str]) -> bool:
    if text in blacklist:
        return False
    # nothing translatable: numbers, units, symbols, format specifiers only
    return re.search(r'[^\W\d_]{3,}', FORMAT_RE.sub('', text)) is not None


def same_placeholders(source: str, translated: str) -> bool:
    if sorted(FORMAT_RE.findall(source)) != sorted(FORMAT_RE.findall(translated)):
        return False
    # numbers (with their sign) must survive translation
    return sorted(NUMBER_RE.findall(source)) == sorted(NUMBER_RE.findall(translated))


def msgmerge(path: Path, pot: Path) -> None:
    # same command as BATOCERA_ES_SYSTEM_BUILD_PO_FILES in batocera-es-system.mk
    subprocess.run(['msgmerge', '-q', '-s', '-U', '--backup=none', '--no-fuzzy-matching', str(path), str(pot)], check=True)


class DeepL:
    """DeepL API client: deep_translator sends the key as auth_key, which DeepL now rejects."""

    # DeepL wants a region for these targets
    TARGETS = {'pt': 'PT-PT', 'zh-CN': 'ZH-HANS', 'zh-TW': 'ZH-HANT', 'no': 'NB', 'en': 'EN-GB'}

    def __init__(self, key: str | None, lang: str):
        if not key:
            raise SystemExit('deepl needs --api-key or DEEPL_API_KEY')
        # free keys end in :fx and use a different host
        host = 'api-free.deepl.com' if key.endswith(':fx') else 'api.deepl.com'
        self.url = f'https://{host}/v2/translate'
        self.headers = {'Authorization': f'DeepL-Auth-Key {key}'}
        self.target = self.TARGETS.get(lang, lang.split('-')[0].upper())

    # DeepL accepts at most 50 texts per request
    BATCH_SIZE = 50

    def translate(self, text: str) -> str:
        return self.translate_batch([text])[0]

    def translate_batch(self, texts: list[str]) -> list[str]:
        r = requests.post(self.url, headers=self.headers, timeout=60,
                          json={'text': texts, 'source_lang': 'EN', 'target_lang': self.target})
        if r.status_code == 403:
            raise RuntimeError('DeepL rejected the API key (403 unauthorized)')
        if r.status_code == 429:
            raise RuntimeError('too many requests')
        if r.status_code == 456:
            raise QuotaExceeded('DeepL quota exceeded (free API: 500k characters a month)')
        r.raise_for_status()
        return [t['text'] for t in r.json()['translations']]


class QuotaExceeded(RuntimeError):
    """The engine's quota is used up: retrying will not help."""


def make_translator(engine: str, lang: str, locale: str, api_key: str | None, email: str | None):
    if engine == 'mymemory':
        # MyMemory wants a region, e.g. fr-FR
        target = locale.replace('_', '-') if '_' in locale else f'{lang}-{lang.upper()}'
        return MyMemoryTranslator(source='en-GB', target=target, email=email)
    if engine == 'deepl':
        key = api_key or os.environ.get('DEEPL_API_KEY')
        return DeepL(key, lang)
    if engine == 'libre':
        key = api_key or os.environ.get('LIBRE_API_KEY')
        return LibreTranslator(source='en', target=lang.split('-')[0], api_key=key)
    return GoogleTranslator(source='en', target=lang)


def wait_turn() -> None:
    """Space requests out over every thread, not per locale."""
    global _next_request
    with _rate_lock:
        now = time.monotonic()
        delay = _next_request - now
        _next_request = max(now, _next_request) + REQUEST_DELAY
    if delay > 0:
        time.sleep(delay)


RATE_LIMIT_HINTS = {
    'google': 'Google Translate refused the request (rate limited or this IP is blocked); try --engine mymemory',
    'mymemory': 'MyMemory quota used up or rate limited for this IP; add --email for a higher daily quota, or wait a day',
    'deepl': 'DeepL rate limited (429), backing off',
    'libre': 'LibreTranslate rate limited; check your API key and plan',
}


def describe_error(exc: Exception, engine: str) -> tuple[str, bool]:
    """Return a readable message and whether it was a rate limit."""
    if isinstance(exc, TooManyRequests) or 'too many requests' in str(exc).lower():
        return RATE_LIMIT_HINTS.get(engine, f'{engine}: too many requests'), True
    return str(exc), False


def machine_translate(translator, texts: list[str], locale: str, engine: str) -> dict[str, str]:
    out: dict[str, str] = {}
    failures = 0
    # engines with a batch call get several strings per request, the rest one at a time
    size = getattr(translator, 'BATCH_SIZE', 1)
    done = 0
    for start in range(0, len(texts), size):
        chunk = texts[start : start + size]
        results = None
        for attempt in range(3):
            wait_turn()
            try:
                if size > 1:
                    results = translator.translate_batch(chunk)
                else:
                    results = [translator.translate(chunk[0])]
                break
            except QuotaExceeded as exc:
                print(f'{locale}: {exc}, giving up', file=sys.stderr)
                return out
            except Exception as exc:
                message, limited = describe_error(exc, engine)
                print(f'{locale}: retry {attempt + 1}: {message}', file=sys.stderr)
                # back off harder when the server says we are rate limited
                time.sleep((60 if limited else 10) * (attempt + 1))
        if results is None or len(results) != len(chunk):
            failures += 1
            if failures >= MAX_FAILURES:
                print(f'{locale}: {failures} failures in a row, giving up', file=sys.stderr)
                break
            continue
        failures = 0
        for source, text in zip(chunk, results):
            if text and same_placeholders(source, text):
                # keep the original's leading/trailing whitespace (e.g. " 3.54 MHz")
                lead = source[: len(source) - len(source.lstrip())]
                trail = source[len(source.rstrip()) :]
                out[source] = f'{lead}{text.strip()}{trail}'
        previous, done = done, start + len(chunk)
        if done // 50 != previous // 50 or done == len(texts):
            print(f'{locale}: {done}/{len(texts)}')
    return out


def write_translations(path: Path, translations: dict[Key, str], fuzzy: bool) -> None:
    """Fill empty msgstr lines in place, leaving the rest of the file byte-for-byte unchanged."""
    lines = path.read_text(encoding='utf-8').split('\n')
    out: list[str] = []
    block_start = 0
    msgctxt: str | None = None
    msgid = ''
    field = None

    for i, line in enumerate(lines):
        if line == '':
            block_start = len(out) + 1
            msgctxt, msgid, field = None, '', None
        elif line.startswith('msgctxt "'):
            field, msgctxt = 'msgctxt', polib.unescape(line[9:-1])
        elif line.startswith('msgid "'):
            field, msgid = 'msgid', polib.unescape(line[7:-1])
        elif line.startswith('"') and field:
            value = polib.unescape(line[1:-1])
            if field == 'msgctxt':
                msgctxt = (msgctxt or '') + value
            elif field == 'msgid':
                msgid += value
        elif line == 'msgstr ""' and (i + 1 == len(lines) or not lines[i + 1].startswith('"')):
            text = translations.get((msgctxt, msgid))
            if text is not None:
                entry = polib.POEntry(msgid=msgid, msgstr=text)
                out.extend(entry._str_field('msgstr', '', '', text, 78))
                if fuzzy:
                    flags = next((j for j in range(block_start, len(out)) if out[j].startswith('#, ')), None)
                    if flags is None:
                        first = next(j for j in range(block_start, len(out)) if not out[j].startswith('#'))
                        out.insert(first, '#, fuzzy')
                    elif 'fuzzy' not in out[flags]:
                        out[flags] += ', fuzzy'
                continue
        else:
            field = None
        out.append(line)

    with path.open('w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out))


def process_locale(path: Path, args: argparse.Namespace, merge: bool, blacklist: set[str]) -> None:
    locale = path.parent.name
    if merge:
        msgmerge(path, LOCALES_DIR / POT_NAME)

    po = polib.pofile(str(path), encoding='utf-8')
    pending = [e for e in po if not e.obsolete and not e.msgstr and not e.msgid_plural and needs_translation(e.msgid, blacklist)]
    print(f'{locale}: {len(pending)} untranslated')

    if locale not in LANG_MAP:
        print(f'{locale}: no language mapping, skipping', file=sys.stderr)
        return
    lang = LANG_MAP[locale]
    if not lang or args.no_translate or args.dry_run or not pending:
        return

    if args.limit is not None:
        pending = pending[: args.limit]
    translator = make_translator(args.engine, lang, locale, args.api_key, args.email)
    found = machine_translate(translator, sorted({e.msgid for e in pending}), locale, args.engine)
    translations = {(e.msgctxt, e.msgid): found[e.msgid] for e in pending if e.msgid in found}
    write_translations(path, translations, args.fuzzy)
    print(f'{locale}: translated {len(translations)}, skipped {len(pending) - len(translations)}')


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('langs', nargs='*', help='locale folders to process (default: all)')
    parser.add_argument('--no-merge', action='store_true', help='do not run msgmerge against the .pot')
    parser.add_argument('--no-translate', action='store_true', help='only merge the .pot, do not translate')
    parser.add_argument('--fuzzy', action='store_true', help='mark machine translations as fuzzy for review')
    parser.add_argument('--limit', type=int, help='translate at most N strings per locale')
    parser.add_argument('--engine', choices=['google', 'mymemory', 'deepl', 'libre'], default='mymemory')
    parser.add_argument('--api-key', help='API key for deepl or libre')
    parser.add_argument('--email', help='email for a higher MyMemory daily quota')
    parser.add_argument('-j', '--jobs', type=int, default=4, help='locales to process at once (default: 4)')
    parser.add_argument('--dry-run', action='store_true', help='only report untranslated counts')
    args = parser.parse_args()

    blacklist = load_blacklist()
    merge = not args.no_merge and not args.dry_run
    if merge and shutil.which('msgmerge') is None:
        print('msgmerge (gettext) not found, skipping merge; use --no-merge to silence', file=sys.stderr)
        merge = False

    po_files = sorted(LOCALES_DIR.glob(f'*/{PO_NAME}'))
    if args.langs:
        po_files = [p for p in po_files if p.parent.name in args.langs]

    with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
        # list() re-raises any exception from a worker
        list(pool.map(lambda path: process_locale(path, args, merge, blacklist), po_files))
    return 0


if __name__ == '__main__':
    sys.exit(main())
