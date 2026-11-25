#!/usr/bin/env python3
"""Update the Switch emulators eden and ryujinx to their latest upstream commit.

Both are commit-pinned git packages on self-hosted Forgejo instances
(git.eden-emu.dev, git.ryujinx.app).  For each, this script asks the Forgejo
API for the newest commit of <PKG>_BRANCH (default: the repo's default branch)
and, with --update, rewrites <PKG>_VERSION and the "# Version: Commits on
<date>" comment.

ryujinx also needs a .NET SDK: its global.json (at the new commit) names the
SDK version and roll-forward policy.  RYUJINX_DOTNET_VERSION is moved to the
newest SDK of that .NET channel that global.json accepts, taken from
builds.dotnet.microsoft.com/dotnet/release-metadata/<channel>/releases.json.

Usage:
    update_switch_emulators.py                  # report only
    update_switch_emulators.py --update         # rewrite the .mk files
    update_switch_emulators.py --update ryujinx # only this one

Also run by update_all_packages.py (kind "switch").  Standard library only.
The patches in the package folders are not checked; review them after updating.
"""
import argparse
import datetime
import json
import re
import subprocess
import sys
import urllib.parse
import urllib.request
from pathlib import Path

PACKAGES = {
    "eden": Path("package/batocera/emulators/eden/eden.mk"),
    "ryujinx": Path("package/batocera/emulators/ryujinx/ryujinx.mk"),
}
SHA_RE = re.compile(r"^[0-9a-f]{40}$")
UA = {"User-Agent": "batocera-update-switch-emulators/1.0"}
DOTNET_META = "https://builds.dotnet.microsoft.com/dotnet/release-metadata/{channel}/releases.json"


def get_json(url, timeout=30):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.load(r)


def get_text(url, timeout=30):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8-sig")


def vkey(v):
    """Sort key for an SDK version such as 11.0.100 or 11.0.100-rc.2.25502.107."""
    main, _, pre = v.partition("-")
    return tuple(int(x) for x in main.split(".")), pre == "", pre


class Pkg:
    def __init__(self, mk_path):
        self.path = Path(mk_path)
        self.name = self.path.stem
        self.text = self.path.read_text(encoding="utf-8")
        self.prefix = self.name.upper().replace("-", "_")
        self.version = self.var("VERSION")

    def var(self, suffix):
        m = re.search(rf"^{self.prefix}_{suffix}\s*=\s*(.*?)\s*$", self.text, re.M)
        return m.group(1) if m else None

    @property
    def web(self):
        """https://host/owner/repo of <PKG>_SITE."""
        return re.sub(r"\.git$", "", (self.var("SITE") or "").rstrip("/"))

    @property
    def api(self):
        u = urllib.parse.urlsplit(self.web)
        return f"{u.scheme}://{u.netloc}/api/v1/repos{u.path}"

    def latest_commit(self):
        """Return (sha, date-or-None, title-or-None, branch) of the branch head."""
        branch = self.var("BRANCH")
        try:
            branch = branch or get_json(self.api)["default_branch"]
            c = get_json(f"{self.api}/commits?sha={urllib.parse.quote(branch)}&limit=1"
                         "&stat=false&verification=false&files=false")[0]
            day = datetime.date.fromisoformat(c["commit"]["committer"]["date"][:10])
            return c["sha"], day, c["commit"]["message"].splitlines()[0], branch
        except Exception as e:
            print(f"{self.name}: Forgejo API failed ({e}), falling back to git ls-remote", file=sys.stderr)
        ref = f"refs/heads/{branch}" if branch else "HEAD"
        out = subprocess.run(["git", "ls-remote", self.web + ".git", ref], capture_output=True, text=True,
                             timeout=120, check=True).stdout.split()
        if not out:
            raise RuntimeError(f"{ref} not found in {self.web}")
        return out[0], None, None, branch

    def commits_behind(self, new):
        """Number of commits from the current pin to new, or None."""
        try:
            return len(get_json(f"{self.api}/compare/{self.version}...{new}", timeout=60).get("commits") or [])
        except Exception:
            return None

    def dotnet_sdk(self, sha):
        """Newest .NET SDK the global.json at sha accepts, or None if there is none to follow."""
        if not self.var("DOTNET_VERSION"):
            return None
        g = json.loads(get_text(f"{self.web}/raw/commit/{sha}/global.json"))["sdk"]
        want, roll = g["version"], g.get("rollForward", "latestPatch")
        prerelease = g.get("allowPrerelease", False)
        channel = ".".join(want.split(".")[:2])
        meta = get_json(DOTNET_META.format(channel=channel))
        sdks = {s["version"] for r in meta.get("releases", []) for s in r.get("sdks", [])}
        sdks.add(meta["latest-sdk"])
        band = int(want.split("-")[0].split(".")[2]) // 100

        def ok(v):
            if "-" in v and not prerelease:
                return False
            if vkey(v) < vkey(want):
                return False
            vband = int(v.split("-")[0].split(".")[2]) // 100
            if roll in ("disable", "patch", "latestPatch"):
                return vband == band
            return True  # feature / latestFeature / minor / major...: anything in the channel at or above it

        cands = sorted(filter(ok, sdks), key=vkey)
        return cands[-1] if cands else want


def check(pkg):
    """Return (status, new_sha, detail) like update_libretro_cores.check()."""
    if not SHA_RE.match(pkg.version or ""):
        return "skip", None, f"{pkg.prefix}_VERSION is not a full commit hash"
    try:
        new, day, title, branch = pkg.latest_commit()
        dotnet = pkg.dotnet_sdk(new)
    except Exception as e:
        return "error", None, str(e)
    old_dotnet = pkg.var("DOTNET_VERSION")
    detail = {"day": day, "title": title, "branch": branch, "dotnet": dotnet, "old_dotnet": old_dotnet}
    changed = new != pkg.version or (dotnet and dotnet != old_dotnet)
    return ("update" if changed else "ok"), new, detail


def apply(pkg, new, detail):
    """Rewrite <PKG>_VERSION, <PKG>_DOTNET_VERSION and the version comment; return (date, note)."""
    day, note = detail.get("day"), ""
    if day is None:
        day, note = datetime.date.today(), " (commit date unavailable, used today's date)"
    text = pkg.path.read_text(encoding="utf-8")
    text = re.sub(rf"^({pkg.prefix}_VERSION\s*=\s*)\S+", lambda m: m.group(1) + new, text, count=1, flags=re.M)
    dotnet = detail.get("dotnet")
    if dotnet and dotnet != detail.get("old_dotnet"):
        text = re.sub(rf"^({pkg.prefix}_DOTNET_VERSION\s*=\s*)\S+", lambda m: m.group(1) + dotnet, text,
                      count=1, flags=re.M)
        note += f", .NET SDK {detail.get('old_dotnet')} -> {dotnet}"
    text = re.sub(r"^# Version: .*$", f"# Version: Commits on {day.strftime('%b %d, %Y')}", text, count=1, flags=re.M)
    pkg.path.write_text(text, encoding="utf-8", newline="\n")
    return day, note


def is_switch_emulator(mk):
    mk = Path(mk)
    return mk.stem in PACKAGES and mk.as_posix().endswith(PACKAGES[mk.stem].as_posix())


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("packages", nargs="*", help="eden and/or ryujinx (default: both)")
    ap.add_argument("--update", action="store_true", help="rewrite the .mk files (default: only report)")
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[2]), help="repository root")
    args = ap.parse_args()
    unknown = set(args.packages) - set(PACKAGES)
    if unknown:
        ap.error(f"unknown package(s): {', '.join(sorted(unknown))} (choose from {', '.join(sorted(PACKAGES))})")

    failures = pending = 0
    for name in args.packages or sorted(PACKAGES):
        pkg = Pkg(Path(args.root) / PACKAGES[name])
        status, new, detail = check(pkg)
        if status == "ok":
            print(f"[ok]     {name}: {pkg.version[:10]} is the latest commit of {detail['branch']}"
                  + (f", .NET SDK {detail['dotnet']}" if detail["dotnet"] else ""))
            continue
        if status != "update":
            failures += status == "error"
            print(f"[{status}]{' ' * (7 - len(status))}{name}: {detail}", file=sys.stderr)
            continue
        pending += 1
        line = f"[update] {name}: {pkg.version[:10]} -> {new[:10]}"
        if new != pkg.version:
            behind = pkg.commits_behind(new)
            if behind:
                line += f" ({behind} new commit{'s' if behind != 1 else ''})"
        else:
            line += " (same commit)"
        print(line)
        if detail["title"] and new != pkg.version:
            print(f"         latest: {detail['title']}")
        if detail["dotnet"] and detail["dotnet"] != detail["old_dotnet"]:
            print(f"         .NET SDK: {detail['old_dotnet']} -> {detail['dotnet']}")
        if args.update:
            day, note = apply(pkg, new, detail)
            print(f"         updated {PACKAGES[name].as_posix()} ({day.strftime('%b %d, %Y')}){note}")

    if pending and not args.update:
        print("Run again with --update to apply.")
    elif pending:
        print("Review the patches in the package folders: they may no longer apply.")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
