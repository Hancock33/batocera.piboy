#!/usr/bin/env python3
"""Update the kodi-resource-language-* packages under package/batocera/kodi.

Each package downloads resource.language.<lang>-<version>.zip from the Kodi
addon mirror (<PKG>_SITE, e.g. https://mirrors.kodi.tv/addons/piers/
resource.language.de_de).  This script reads the mirror's directory listing,
picks the highest version and, with --update, rewrites <PKG>_VERSION and the
"# Version: Commits on <date>" comment (date = upload date on the mirror).
The addon repository in <PKG>_SITE (piers, omega, ...) is kept as is: it
follows the Kodi version, so change it by hand when Kodi is bumped.

Usage:
    update_kodi_languages.py                  # report only
    update_kodi_languages.py --update         # rewrite the .mk files
    update_kodi_languages.py --update de_de   # only these (language or .mk name)

Also run by update_all_packages.py (kind "kodi").  Standard library only.
"""
import argparse
import datetime
import re
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

PKG_GLOB = "kodi-resource-language-*/*.mk"
KODI_REL = Path("package/batocera/kodi")
UA = {"User-Agent": "batocera-update-kodi-languages/1.0"}
SITE_HOST = "mirrors.kodi.tv/addons/"
# <a href="resource.language.de_de-11.0.113.zip" ...>...</a></td><td>169.0 KiB</td><td>2026-Nov-14 21:48</td>
ROW_RE = r'href="{addon}-([0-9][0-9.]*)\.zip".*?(\d{{4}}-[A-Za-z]{{3}}-\d{{2}})'


class Pkg:
    def __init__(self, mk_path):
        self.path = Path(mk_path)
        self.name = self.path.stem
        self.text = self.path.read_text(encoding="utf-8")
        m = re.search(r"^(\w+)_VERSION\s*=\s*(\S+)\s*$", self.text, re.M)
        self.prefix, self.version = (m.group(1), m.group(2)) if m else (None, None)

    def var(self, suffix):
        if not self.prefix:
            return None
        m = re.search(rf"^{self.prefix}_{suffix}\s*=\s*(.*?)\s*$", self.text, re.M)
        return m.group(1) if m else None

    @property
    def site(self):
        return self.var("SITE")

    @property
    def addon(self):
        return self.var("PLUGINNAME") or (self.site or "").rstrip("/").rsplit("/", 1)[-1]


def is_kodi_language(mk):
    """True for a kodi-resource-language-* .mk file that downloads from the Kodi mirror."""
    mk = Path(mk)
    if not mk.parent.name.startswith("kodi-resource-language-"):
        return False
    site = Pkg(mk).site or ""
    return SITE_HOST in site


def find_packages(root, names=()):
    pkgs = []
    for mk in sorted((Path(root) / KODI_REL).glob(PKG_GLOB)):
        lang = mk.parent.name[len("kodi-resource-language-"):]
        if names and not ({mk.stem, mk.parent.name, lang} & set(names)):
            continue
        if is_kodi_language(mk):
            pkgs.append(Pkg(mk))
    return pkgs


def vkey(v):
    return tuple(int(x) for x in v.split(".") if x.isdigit())


def latest(pkg):
    """Return (version, upload date) of the newest zip in the mirror listing."""
    req = urllib.request.Request(pkg.site.rstrip("/") + "/", headers=UA)
    with urllib.request.urlopen(req, timeout=60) as r:
        html = r.read().decode("utf-8", "replace")
    rows = re.findall(ROW_RE.format(addon=re.escape(pkg.addon)), html)
    if not rows:
        raise RuntimeError(f"no {pkg.addon}-<version>.zip in {pkg.site}/")
    ver, date = max(rows, key=lambda r: vkey(r[0]))
    try:
        day = datetime.datetime.strptime(date, "%Y-%b-%d").date()
    except ValueError:
        day = None
    return ver, day


def check(pkg):
    """Return (status, new_version, detail) like update_libretro_cores.check()."""
    if not pkg.version or not pkg.site:
        return "skip", None, "no _VERSION/_SITE line"
    if "$(" in pkg.version:
        return "skip", None, "version is a variable"
    try:
        new, day = latest(pkg)
    except Exception as e:
        return "error", None, str(e)
    if vkey(new) <= vkey(pkg.version):
        return "ok", new, {"day": day}
    return "update", new, {"day": day}


def apply(pkg, new, detail):
    """Rewrite <PKG>_VERSION and the version comment; return (date, note)."""
    day, note = detail.get("day"), ""
    if day is None:
        day, note = datetime.date.today(), " (upload date unavailable, used today's date)"
    text = pkg.path.read_text(encoding="utf-8")
    text = re.sub(rf"^({pkg.prefix}_VERSION\s*=\s*)\S+", lambda m: m.group(1) + new, text, count=1, flags=re.M)
    text = re.sub(r"^# Version: .*$", f"# Version: Commits on {day.strftime('%b %d, %Y')}", text, count=1, flags=re.M)
    pkg.path.write_text(text, encoding="utf-8", newline="\n")
    return day, note


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("packages", nargs="*", help="languages (de_de) or package names; default: all")
    ap.add_argument("--update", action="store_true", help="rewrite the .mk files (default: only report)")
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[2]), help="repository root")
    ap.add_argument("-j", "--jobs", type=int, default=8)
    args = ap.parse_args()

    pkgs = find_packages(args.root, args.packages)
    if not pkgs:
        print("no kodi-resource-language packages found", file=sys.stderr)
        return 1

    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        results = list(ex.map(check, pkgs))

    failures = updated = pending = 0
    for pkg, (status, new, detail) in zip(pkgs, results):
        if status == "ok":
            print(f"[ok]     {pkg.name}: {pkg.version}")
        elif status in ("error", "skip"):
            failures += status == "error"
            print(f"[{status}]{' ' * (7 - len(status))}{pkg.name}: {detail}")
        else:
            pending += 1
            print(f"[update] {pkg.name}: {pkg.version} -> {new}")
            if args.update:
                day, note = apply(pkg, new, detail)
                updated += 1
                print(f"         ({day.strftime('%b %d, %Y')}){note}")

    if pending and not args.update:
        print("Run again with --update to apply.")
    elif args.update:
        print(f"\nupdated {updated} package(s), {failures} failure(s)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
