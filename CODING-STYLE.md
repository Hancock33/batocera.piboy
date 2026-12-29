# Coding style: `*.mk` and `Config.in`

Conventions for packages under `package/batocera/` and `python-src/`. They
follow Buildroot's style, with the fork-specific differences listed below. When
in doubt, copy `package/batocera/emulators/duckstation`, which the examples come
from. The few that show something DuckStation does not use name their package.

## Spelling and grammar (all files)

Check the spelling and grammar of everything in the repository against
British English (`en_GB`), e.g. "colour", "initialise", "behaviour",
"licence" as a noun. This covers comments, `help` text, documentation,
scripts, messages shown to the user, patch descriptions and so on, in every
file type.

- `*.emulator.yml` and `*.libretro.core.yml` files are exempt; do not check
  or correct them.
- Code, option names, upstream identifiers and quoted upstream text stay as
  they are.
- Product and system names keep their official spelling and capitalisation,
  even where it is not British English, e.g. "GameCube", "Color Computer",
  "Game Boy Color".

## `*.mk` files

### Header

```make
################################################################################
#
# duckstation
#
################################################################################
# Version: Commits on Dec 29, 2026
DUCKSTATION_VERSION = cd07dfb12f76de5ffb3d6f8f4b7f1a4adea7badb
# from git describe, update it with the version
DUCKSTATION_BUILD_NUMBER = 13419
DUCKSTATION_SITE = $(call github,stenzek,duckstation,$(DUCKSTATION_VERSION))
DUCKSTATION_LICENSE = CC-BY-NC-ND-4.0, PolyForm-Strict-1.0.0
DUCKSTATION_LICENSE_FILES = LICENSE
DUCKSTATION_DEPENDENCIES += cpuinfo duckstation-common duckstation-patches ecm ffmpeg
DUCKSTATION_DEPENDENCIES += fontconfig freetype harfbuzz jpeg libbacktrace libcurl libpng
DUCKSTATION_DEPENDENCIES += libsoundtouch libxcb libzip noto-cjk-fonts plutosvg plutovg qt6base
DUCKSTATION_DEPENDENCIES += qt6tools sdl3 spirv-cross sqlite stenzek-shaderc
DUCKSTATION_DEPENDENCIES += udev wayland webp xlib_libX11 zlib zstd
DUCKSTATION_EMULATOR_INFO = duckstation.duckstation.core.yml

DUCKSTATION_SUPPORTS_IN_SOURCE_BUILD = NO
```

- 80-column `#` banner with the package name, as in Buildroot.
- `# Version:` comes right after the banner, with no blank line in between.
  It is updated with the version bump. Ignore `check-package`'s
  blank-line-after-header warning.
- Packages without upstream sources, such as those in `python-src/`, have no
  `# Version:` line and keep the blank line after the banner.

### Variable block

Order the basic variables like this, one per line, `NAME = value`, with a
single space on each side of `=` (no alignment padding):

1. `_VERSION`
2. `_SOURCE` (keep it even if it equals Buildroot's default: removing it breaks
   downloads; ignore that `check-package` warning)
3. `_SITE`, `_SITE_METHOD`, `_GIT_SUBMODULES`
4. `_LICENSE`, `_LICENSE_FILES`
5. `_DEPENDENCIES` (see below)
6. `_EMULATOR_INFO` for emulators
7. `_USE_GCC = YES`, only for packages that must be built with GCC (see below)

A helper variable that belongs to the version, such as
`DUCKSTATION_BUILD_NUMBER`, goes straight after `_VERSION`.

Fetch GitHub sources as a tarball with `$(call github,...)`. Only use
`_SITE_METHOD = git` for a GitHub repository when the build needs its
submodules, together with `_GIT_SUBMODULES = YES`.

The exception is a very large repository, where every version bump would
download a big new archive but the git cache only fetches the changes, or one
whose submodules are not needed. Leave out `_GIT_SUBMODULES` and say why in a
comment after `_SITE_METHOD`, as in
`package/batocera/emulators/retroarch/libretro/libretro-vba-m`:

```make
LIBRETRO_VBA_M_SITE = https://github.com/visualboyadvance-m/visualboyadvance-m
LIBRETRO_VBA_M_SITE_METHOD = git
# No GIT_SUBMODULES: git is only used to avoid a 222MB archive on every version bump
LIBRETRO_VBA_M_LICENSE = GPL-2.0
```

Target packages are built with clang by default. `_USE_GCC = YES` switches a
package back to GCC. It is the last line of the block, straight after
`_EMULATOR_INFO`, or after whichever earlier variable comes last if the package
has none, as in `package/batocera/emulators/amiberry`:

```make
AMIBERRY_DEPENDENCIES += host-pkgconf
AMIBERRY_EMULATOR_INFO = amiberry.emulator.yml
AMIBERRY_USE_GCC = YES

AMIBERRY_SUPPORTS_IN_SOURCE_BUILD = NO
```

Leave a blank line before the next group (build options, conditionals,
`define` blocks).

### Dependencies

- List dependencies in alphabetical order, at most **8 per line**, and keep
  each line within **104 characters** (move a name to the next line if
  needed). When there are more, continue on further `<PKG>_DEPENDENCIES +=`
  lines (no `\` continuations). The first line may use `=` or `+=`.
- Put all `host-*` dependencies on a **line of their own**, after the target
  dependencies, e.g. `<PKG>_DEPENDENCIES += host-clang host-spirv-cross`.
  The 8-per-line limit applies to that line too.
- Dependencies that depend on a Kconfig option go in the matching `ifeq`
  block, not in the main list.

### Build options

- One option per line, using `+=`:

  ```make
  DUCKSTATION_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE
  DUCKSTATION_CONF_OPTS += -DENABLE_DISCORD_PRESENCE=OFF
  ```

- Do not use `\` continuation lists for options.
- Within a block of consecutive `_CONF_OPTS` lines, sort the lines
  alphabetically by option name (e.g. `-DBUILD_SHARED_LIBS` before
  `-DCMAKE_INTERPROCEDURAL_OPTIMIZATION` before `-DENABLE_DISCORD_PRESENCE`).
  A blank line, comment or `ifeq` starts a new block, so lines in an `ifeq`
  block are sorted on their own.
- Do not add `-no-pie` to Qt applications: it copy-relocates Qt metaobjects
  and the GUI segfaults at start.

### Conditionals

```make
ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
DUCKSTATION_DEPENDENCIES += qt6wayland
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
DUCKSTATION_CONF_OPTS += -DENABLE_VULKAN=ON
else
DUCKSTATION_CONF_OPTS += -DENABLE_VULKAN=OFF
endif
```

- Test Kconfig symbols with `ifeq ($(BR2_...),y)`, or `ifneq` when there is
  only something to do if the symbol is off.
- Lines inside `ifeq`/`else`/`endif` are not indented.
- A short comment above a conditional explains *why*, not what.

### `define` blocks

```make
define DUCKSTATION_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/bin/duckstation
	cp -r $(@D)/buildroot-build/bin $(TARGET_DIR)/usr/bin/duckstation
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/bin/duckstation/resources/fonts $(DUCKSTATION_PKGDIR)/fa-solid-900.ttf
endef
```

- Command lines are indented with one tab.
- Keep each `$(INSTALL) src dest` command on a single line, however long; do
  not split it with `\`. A `; \` or `&& \` that joins commands in a shell loop
  or `if` is fine.
- Use `$(@D)`, `$(<PKG>_PKGDIR)`, `$(TARGET_DIR)`, `$(STAGING_DIR)` rather
  than hard-coded paths.
- Name hooks `<PKG>_<WHAT>` and register them straight after their `endef`, e.g.
  `DUCKSTATION_POST_PATCH_HOOKS += DUCKSTATION_SET_SCMVERSION`.
- Never create symlinks under `/userdata`; copy files or configure paths.
  Links elsewhere in the target that point to `/userdata` are fine.

### Footer

The `$(eval ...)` calls end the file, infrastructure first:

```make
$(eval $(cmake-package))
$(eval $(emulator-info-package))
```

Emulators declare their yml with `<PKG>_EMULATOR_INFO` plus
`$(eval $(emulator-info-package))`. Where a yml depends on a Kconfig option,
register all of the package's yml files with the helpers from
`package/batocera/pkg-emulator-info.mk` instead of setting `_EMULATOR_INFO`,
as in `package/batocera/emulators/dolphin-emu`:

```make
$(eval $(call register,dolphin.emulator.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_VULKAN,gfxbackend.dolphin.emulator.yml))
```

These calls go where `_EMULATOR_INFO` would be, not in the footer. Do not put
`_EMULATOR_INFO` in an `ifeq` block: the translation and systems report targets
need the full list of yml files, which only the helpers record. New packages
without a conditional yml should not use `register`.

### Patches

Name patches `NNN-short-description.patch`, e.g.
`004-font.patch`. Numbering may start at `000`.
Patch in this fork only; nothing is sent upstream.

New patches should start with a git-style header and a short description:

```
From 0000000000000000000000000000000000000000 Mon Sep 17 00:00:00 2001
From: Cyberdyne Systems <model101@skynet.com>
Date: Thu, 1 Jan 2026 08:52:46 +0000
Subject: [PATCH] imgui_manager: use fa-solid-900.ttf

Match the name of the installed Font Awesome file.
---
 src/util/imgui_manager.cpp |    2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/src/util/imgui_manager.cpp b/src/util/imgui_manager.cpp
```

- The header is recommended, not enforced. Do not report or fix a patch
  because its header is missing or incomplete.
- `From:` is the author named in the patch, or for a patch written for
  Batocera, whoever first added it. Use
  `Cyberdyne Systems <model101@skynet.com>` when the author is unknown, and
  for patches by the maintainer of this fork.
- `Date:` is when the patch was first added to this repository.
- Keep a full header that a patch already has, as well as any links, licences
  and sign-offs.
- The list of changed files under `---` is optional.

## `Config.in` files

```kconfig
config BR2_PACKAGE_DUCKSTATION
	bool "duckstation"
	depends on BR2_PACKAGE_HAS_UDEV
	select BR2_PACKAGE_BATOCERA_QT6
	select BR2_PACKAGE_BATOCERA_SDL3
	select BR2_PACKAGE_CPUINFO
	...
	select BR2_PACKAGE_PLUTOVG
	select BR2_PACKAGE_QT6WAYLAND		if BR2_PACKAGE_BATOCERA_WAYLAND
	select BR2_PACKAGE_SPIRV_CROSS
	...
	select BR2_PACKAGE_ZSTD

	help
	  DuckStation - PlayStation 1, aka. PSX Emulator

	  https://github.com/stenzek/duckstation
```

- Order: `bool` prompt, `default` (if any), `depends on`, `select`, blank line,
  `help`.
- Attributes are indented with one tab; help text with one tab plus two
  spaces.
- The prompt is the package name in lower case. Sub-options of a package may
  use a short description instead.
- Wrap help text at 72 columns, counting the tab as 8, so at most 62
  characters of text per line. URLs are not wrapped, even if longer.
- End the help text with the upstream URL, after an empty line. Sub-options and
  packages without an upstream project have none.
- One `select` per line.
- **`select` lines are sorted alphabetically** by the full symbol name, e.g.
  `BR2_PACKAGE_BATOCERA_SDL3` comes before `BR2_PACKAGE_CPUINFO`. Conditional
  selects sort in place by the selected symbol, not by their condition, so
  `QT6WAYLAND ... if ...` sits between `PLUTOVG` and `SPIRV_CROSS`.
- Sort `depends on` lines alphabetically the same way, ignoring a leading `!`.
- Put a condition on the same line as its `select`. If an entry has several
  conditional selects, pad `if` with spaces into a column; a single one needs
  no padding.
- A short trailing `# comment` may say why a `select` or `depends on` is
  needed.
- New `select`/`depends on` lines can create recursive dependencies: check
  with `scripts/dev/check_defconfigs.py` or a `batox86` build on the build host.
- `package/batocera/core/batocera-system/Config.in` is exempt from these
  rules; leave its layout as it is.
- Source every new package from the top-level `Config.in`, which is indented
  with two spaces per menu level. Packages used only by the unsupported boards
  in `configs/unsupported/` stay sourced there too (see `FORK.md`). Only the
  unused packages in `package/batocera/sources/` are left out.

## Related

- Emulator/core yml feature labels and choices must be ASCII only, or
  `xgettext` fails.
- `.editorconfig` sets the indentation, line endings (LF) and final newline for
  every file type. CI strips trailing whitespace from `.mk`, `.in`, `.py` and
  `.yml` files.
- Python follows the `ruff` and `pyright` settings in `pyproject.toml`; run
  `uv run prek --all-files` and `scripts/dev/lint_python.sh`.
- `scripts/dev/check_shell_syntax.sh` checks shell scripts and
  `scripts/dev/check_defconfigs.py` loads the config and recipes of every
  board. CI runs both.
