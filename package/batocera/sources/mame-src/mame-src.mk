################################################################################
#
# mame-src
#
################################################################################
# Version: Commits on Jul 30, 2026
MAME_SRC_VERSION = mame0289
MAME_SRC_SITE = $(call github,mamedev,mame,$(MAME_SRC_VERSION))
MAME_SRC_LICENSE = MAME
MAME_SRC_DEPENDENCIES = alsa-lib asio expat flac fontconfig glm
MAME_SRC_DEPENDENCIES += jpeg libportmidi portaudio pugixml rapidjson
MAME_SRC_DEPENDENCIES += sdl3 sdl3_ttf sqlite zlib zstd
MAME_SRC_DEPENDENCIES += host-python3

MAME_SRC_CROSS_ARCH = unknown
MAME_SRC_CROSS_OPTS = PRECOMPILE=1
MAME_SRC_CFLAGS += -I$(@D)/3rdparty/asio/include -pipe -w

# Follow BR2_JLEVEL (nproc + 1 when unset)
MAME_SRC_JOBS = $(PARALLEL_JOBS)

# ThinLTO generates code at link time, out of reach of ccache. Keep its own
# cache beside the ccache data (also used by libretro-mame-src).
MAME_SRC_THINLTO_CACHE_DIR = $(call qstrip,$(BR_CACHE_DIR))/thinlto-mame
MAME_SRC_THINLTO_LDOPTS = -Wl,--plugin-opt=cache-dir=$(MAME_SRC_THINLTO_CACHE_DIR)
MAME_SRC_THINLTO_LDOPTS += -Wl,--plugin-opt=cache-policy=prune_after=720h:cache_size_bytes=10g

MAME_SRC_TOOLS = castool chdman floptool imgtool jedutil ldresample ldverify romcmp

# Release tarball
MAME_SRC_DIST_DIR = $(@D)/batocera-dist
MAME_SRC_TARBALL = mame-$(MAME_SRC_CROSS_ARCH)-$(subst mame,,$(MAME_SRC_VERSION)).tar.xz

ifeq ($(BR2_x86_64),y)
MAME_SRC_EXTRA_ARGS += PLATFORM=x86
MAME_SRC_CROSS_ARCH = x86_64
else ifeq ($(BR2_aarch64),y)
MAME_SRC_EXTRA_ARGS += PLATFORM=arm64
MAME_SRC_CROSS_ARCH = aarch64
endif

# Wayland
ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
MAME_SRC_DEPENDENCIES += wayland wayland-protocols
MAME_SRC_CROSS_OPTS += USE_WAYLAND=1
else
MAME_SRC_CROSS_OPTS += USE_WAYLAND=0
endif

# Disable OpenGL if we don't have it
ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
MAME_SRC_DEPENDENCIES += libgl
else
MAME_SRC_CROSS_OPTS += NO_OPENGL=1 NO_USE_BGFX_KHRONOS=1
endif

# Lightgun and mouse drivers
ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
MAME_SRC_DEPENDENCIES += udev
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
MAME_SRC_DEPENDENCIES += xlib_libX11 xlib_libXext xlib_libXi xlib_libXinerama
endif

# Handle alsa vs pulse/pipewire audio stack
ifeq ($(BR2_PACKAGE_PULSEAUDIO),y)
MAME_SRC_DEPENDENCIES += pulseaudio
else
MAME_SRC_CROSS_OPTS += NO_USE_PULSEAUDIO=1
endif

ifeq ($(BR2_PACKAGE_PIPEWIRE),y)
MAME_SRC_DEPENDENCIES += pipewire
MAME_SRC_CFLAGS += -I$(STAGING_DIR)/usr/include/pipewire-0.3 -I$(STAGING_DIR)/usr/include/spa-0.2
else
MAME_SRC_CROSS_OPTS += NO_USE_PIPEWIRE=1
endif

ifeq ($(BR2_PACKAGE_BATOCERA_QT6),y)
MAME_SRC_CROSS_OPTS += QT_HOME="$(STAGING_DIR)/usr"
endif

define MAME_SRC_BUILD_CMDS
	# First, we need to build genie for host
	cd $(@D); \
	PATH="$(HOST_DIR)/bin:$$PATH" \
	$(MAKE) -j$(MAME_SRC_JOBS) TARGETOS=linux OSD=sdl3 genie \
	TARGET=mame SUBTARGET=tiny \
	NO_X11=1 USE_SDL=0 \
	USE_QTDEBUG=0 DEBUG=0 IGNORE_GIT=1 MPARAM=""

	# Compile emulation target (MAME)
	cd $(@D); \
	CCACHE_SLOPPINESS="pch_defines,time_macros,include_file_ctime,include_file_mtime" \
	CFLAGS="--sysroot=$(STAGING_DIR) $(MAME_SRC_CFLAGS)" \
	CXXFLAGS="--sysroot=$(STAGING_DIR) $(MAME_SRC_CFLAGS)" \
	LDFLAGS="$(TARGET_LDFLAGS) --sysroot=$(STAGING_DIR)" \
	PATH="$(HOST_DIR)/bin:$$PATH" \
	PKG_CONFIG_PATH="$(STAGING_DIR)/usr/lib/pkgconfig" \
	PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY) --define-prefix" \
	SYSROOT="$(STAGING_DIR)" \
	$(MAKE) -j$(MAME_SRC_JOBS) TARGETOS=linux OSD=sdl3 \
	$(MAME_SRC_EXTRA_ARGS) \
	$(MAME_SRC_CROSS_OPTS) \
	ARCHOPTS=-fuse-ld=mold \
	LDOPTS="-lasound -lfontconfig $(MAME_SRC_THINLTO_LDOPTS)" \
	NOWERROR=1 \
	OPENMP=0 \
	AR="$(TARGET_AR)" \
	CC="$(TARGET_CC)" \
	CXX="$(TARGET_CXX)" \
	LD="$(TARGET_LD)" \
	SUBTARGET=mame \
	TARGET=mame \
	TOOLS=1 \
	USE_QTDEBUG=0 DEBUG=0 IGNORE_GIT=1 \
	USE_SYSTEM_LIB_ASIO=1 \
	USE_SYSTEM_LIB_EXPAT=1 \
	USE_SYSTEM_LIB_FLAC=1 \
	USE_SYSTEM_LIB_GLM=1 \
	USE_SYSTEM_LIB_JPEG=1 \
	USE_SYSTEM_LIB_PORTAUDIO=1 \
	USE_SYSTEM_LIB_PORTMIDI=1 \
	USE_SYSTEM_LIB_PUGIXML=1 \
	USE_SYSTEM_LIB_RAPIDJSON=1 \
	USE_SYSTEM_LIB_SQLITE3=1 \
	USE_SYSTEM_LIB_ZLIB=1 \
	USE_SYSTEM_LIB_ZSTD=1 \
	OPTIMIZE=2 LTO=1 OPT_FLAGS=$(BR2_TARGET_OPTIMIZATION) PTR64=1
endef

define MAME_SRC_INSTALL_TARGET_CMDS
	rm -rf $(MAME_SRC_DIST_DIR)
	$(INSTALL) -d $(MAME_SRC_DIST_DIR)/usr/bin/mame/ctrlr
	$(INSTALL) -d $(MAME_SRC_DIST_DIR)/usr/bin/mame/docs/{legal,man,swlist}

	# Install binaries and default distro
	$(INSTALL) -D -m 0755 -t $(MAME_SRC_DIST_DIR)/usr/bin/mame $(@D)/mame $(addprefix $(@D)/,$(MAME_SRC_TOOLS))
	$(HOST_DIR)/bin/llvm-strip $(addprefix $(MAME_SRC_DIST_DIR)/usr/bin/mame/,mame $(MAME_SRC_TOOLS))
	cp $(@D)/{COPYING,README.md,uismall.bdf} $(MAME_SRC_DIST_DIR)/usr/bin/mame/
	cp -r $(@D)/{artwork,bgfx,hash,hlsl,ini,keymaps,language,plugins,roms,samples,web} $(MAME_SRC_DIST_DIR)/usr/bin/mame/

	# Delete .po translation files
	find $(MAME_SRC_DIST_DIR)/usr/bin/mame/language -name "*.po" -type f -delete

	# Delete bgfx shaders for DX9/DX11/Metal
	rm -Rf $(MAME_SRC_DIST_DIR)/usr/bin/mame/bgfx/shaders/metal/
	rm -Rf $(MAME_SRC_DIST_DIR)/usr/bin/mame/bgfx/shaders/dx*/

	# Pack (root-owned, streamed straight into xz) and publish
	set -o pipefail; \
	$(TAR) -C $(MAME_SRC_DIST_DIR) --owner=0 --group=0 --numeric-owner -cf - . | \
		xz -T0 -7 -v > $(@D)/$(MAME_SRC_TARBALL)
	mv $(@D)/$(MAME_SRC_TARBALL) /mnt/smb/
	rm -rf $(MAME_SRC_DIST_DIR)
endef

$(eval $(generic-package))
