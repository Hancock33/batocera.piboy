# Coding style: `*.mk` and `Config.in`

Conventions for packages under `package/batocera/`. They follow Buildroot's
style, with the fork-specific differences listed below. When in doubt, copy
`package/batocera/emulators/duckstation`, which is used as the example
throughout.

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
# Version: Commits on Dec 24, 2026
DUCKSTATION_VERSION = 5d7bb47b5920a14b691147ac1da0b1fd421970ff
DUCKSTATION_SITE = $(call github,stenzek,duckstation,$(DUCKSTATION_VERSION))
DUCKSTATION_LICENSE = CC-BY-NC-ND-4.0, PolyForm-Strict-1.0.0
DUCKSTATION_LICENSE_FILES = LICENSE
DUCKSTATION_DEPENDENCIES += boost cpuinfo duckstation-common duckstation-patches ecm ffmpeg fmt
DUCKSTATION_DEPENDENCIES += fontconfig freetype harfbuzz jpeg libbacktrace libcurl libdrm libevdev
DUCKSTATION_DEPENDENCIES += libpng libsoundtouch libxcb libxkbcommon libzip noto-cjk-fonts plutosvg
DUCKSTATION_DEPENDENCIES += plutovg qt6base qt6svg qt6tools sdl3 spirv-cross sqlite stenzek-shaderc
DUCKSTATION_DEPENDENCIES += udev wayland webp xlib_libX11 zlib zstd
DUCKSTATION_DEPENDENCIES += host-clang host-spirv-cross
DUCKSTATION_EMULATOR_INFO = duckstation.duckstation.core.yml

DUCKSTATION_SUPPORTS_IN_SOURCE_BUILD = NO
```

- 80-column `#` banner with the package name, as in Buildroot.
- `# Version:` comes right after the banner, with no blank line in between.
  It is updated with the version bump. Ignore `check-package`'s
  blank-line-after-header warning.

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

Leave a blank line before the next group (build options, conditionals,
`define` blocks).

### Dependencies

- List dependencies in alphabetical order, at most **8 per line**, and keep
  each line within **104 characters** (move a name to the next line if
  needed). When there
  are more, continue on further `<PKG>_DEPENDENCIES +=` lines (no `\`
  continuations).
- Put all `host-*` dependencies on a **line of their own**, after the target
  dependencies, e.g. `DUCKSTATION_DEPENDENCIES += host-clang host-spirv-cross`.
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

- Test a single Kconfig symbol with `ifeq ($(BR2_...),y)`, or
  `ifneq ($(BR2_...),y)` when only the "not set" case matters.
- To require several symbols, join them and compare with one `y` for each:
  `ifeq ($(BR2_A)$(BR2_B),yy)`.
- To require at least one of several symbols, check that the joined value is
  not empty: `ifneq ($(BR2_A)$(BR2_B),)`.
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
  not split it with `\`.
- Use `$(@D)`, `$(<PKG>_PKGDIR)`, `$(TARGET_DIR)`, `$(STAGING_DIR)` rather
  than hard-coded paths.
- Name hooks `<PKG>_<WHAT>` and register them with
  `<PKG>_POST_INSTALL_TARGET_HOOKS += <PKG>_<WHAT>`.
- Never create symlinks under `/userdata`; copy files or configure paths.

### Footer

The `$(eval ...)` calls end the file, infrastructure first:

```make
$(eval $(cmake-package))
$(eval $(emulator-info-package))
```

Emulators declare their yml with `<PKG>_EMULATOR_INFO` plus
`$(eval $(emulator-info-package))`. A few older packages use
`$(eval $(call register,...))`; new packages should not.

### Patches

Name patches `NNN-short-description.patch`, e.g.
`001-find-active-slot.patch`. Patch in this fork only; nothing is sent
upstream.

## `Config.in` files

```kconfig
config BR2_PACKAGE_DUCKSTATION
	bool "duckstation"
	depends on BR2_PACKAGE_HAS_UDEV
	select BR2_PACKAGE_BATOCERA_QT6
	select BR2_PACKAGE_BATOCERA_SDL3
	select BR2_PACKAGE_BOOST
	...
	select BR2_PACKAGE_PLUTOVG
	select BR2_PACKAGE_QT6WAYLAND      if BR2_PACKAGE_BATOCERA_WAYLAND
	select BR2_PACKAGE_SPIRV_CROSS
	...
	select BR2_PACKAGE_ZSTD

	help
	  DuckStation - PlayStation 1, aka. PSX Emulator

	  https://github.com/stenzek/duckstation
```

- Order: `bool` prompt, `depends on`, `select`, blank line, `help`.
- Attributes are indented with one tab; help text with one tab plus two
  spaces.
- The prompt is the package name in lower case.
- Wrap help text at 72 columns, counting the tab as 8, so at most 62
  characters of text per line. URLs are not wrapped, even if longer.
- End the help text with the upstream URL, after an empty line.
- One `select` per line.
- **`select` lines are sorted alphabetically** by the full symbol name, e.g.
  `BR2_PACKAGE_BATOCERA_SDL3` comes before `BR2_PACKAGE_BOOST`. Conditional
  selects sort in place by the selected symbol, not by their condition, so
  `QT6WAYLAND ... if ...` sits between `PLUTOVG` and `SPIRV_CROSS`.
- A blank line or comment between `select` lines starts a new block, and each
  block is sorted on its own, e.g. in `batocera-nvidia` and `batocera-wine`.
- Sort `depends on` lines alphabetically the same way.
- Put a condition on the same line as its `select`, with `if` padded with
  spaces into a column.
- New `select`/`depends on` lines can create recursive dependencies: check
  with a `batox86` build on the build host.
- `package/batocera/core/batocera-system/Config.in` is exempt from these
  rules; leave its layout as it is.
- Source every package from the top-level `Config.in`, including those used
  only by the unsupported boards in `configs/unsupported/`. The exceptions are
  `mame-src`, `libretro-mame-src` and `mono-src` in `package/batocera/sources/`,
  which are kept but not sourced.

## Related

- Emulator/core yml feature labels and choices must be ASCII only, or
  `xgettext` fails. The exception is a string listed in
  `package/batocera/emulationstation/batocera-es-system/locales/blacklisted-words.txt`,
  which is never passed to `xgettext`, e.g. the language names in
  `_shared.emulator.yml`.
