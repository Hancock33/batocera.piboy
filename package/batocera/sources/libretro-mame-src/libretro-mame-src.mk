################################################################################
#
# libretro-mame-src
#
################################################################################
# Version: Commits on Dec 26, 2026
LIBRETRO_MAME_SRC_VERSION = 201692b36c4c4e61f1d430595d3c63a025a1dfd6
LIBRETRO_MAME_SRC_SITE = $(call github,hancock33,lr-mame,$(LIBRETRO_MAME_SRC_VERSION))
LIBRETRO_MAME_SRC_LICENSE = MAME
LIBRETRO_MAME_SRC_DEPENDENCIES = alsa-lib fontconfig sdl2 sdl2_ttf zlib
LIBRETRO_MAME_SRC_DEPENDENCIES += host-python3

ifeq ($(BR2_x86_64),y)
LIBRETRO_MAME_SRC_EXTRA_ARGS += LIBRETRO_CPU=x86_64
else ifeq ($(BR2_aarch64),y)
LIBRETRO_MAME_SRC_EXTRA_ARGS += LIBRETRO_CPU=arm64
endif

# Follow BR2_JLEVEL (nproc + 1 when unset)
LIBRETRO_MAME_SRC_JOBS = $(PARALLEL_JOBS)

# Named after the MAME release this core tracks (see mame-src.mk).
LIBRETRO_MAME_SRC_DIST_DIR = $(@D)/batocera-dist
LIBRETRO_MAME_SRC_TARBALL = libretro-mame-$(MAME_SRC_CROSS_ARCH)-$(subst mame,,$(MAME_SRC_VERSION)).tar.xz

define LIBRETRO_MAME_SRC_BUILD_CMDS
	# First, we need to build genie for host
	cd $(@D); \
		PATH="$(HOST_DIR)/bin:$$PATH" \
		$(MAKE) -j$(LIBRETRO_MAME_SRC_JOBS) TARGETOS=linux OSD=sdl genie \
		TARGET=mame SUBTARGET=tiny \
		NO_USE_PORTAUDIO=1 NO_X11=1 USE_SDL=0 \
		USE_QTDEBUG=0 DEBUG=0 IGNORE_GIT=1 MPARAM=""

	# Compile emulation target (MAME)
	CCACHE_COMPILERCHECK="$(TARGET_CLANG_CCACHE_CHECK)" \
	CCACHE_SLOPPINESS="pch_defines,time_macros,include_file_ctime,include_file_mtime" \
	CFLAGS="--sysroot=$(STAGING_DIR) -pipe -w" \
	CXXFLAGS="--sysroot=$(STAGING_DIR) -pipe -w" \
	LDFLAGS="$(TARGET_LDFLAGS) --sysroot=$(STAGING_DIR)" \
	PATH="$(HOST_DIR)/bin:$$PATH" \
	PKG_CONFIG_PATH="$(STAGING_DIR)/usr/lib/pkgconfig" \
	PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY) --define-prefix" \
	SYSROOT="$(STAGING_DIR)" \
		$(MAKE) -j$(LIBRETRO_MAME_SRC_JOBS) -C $(@D)/ -f Makefile.libretro \
		$(LIBRETRO_MAME_SRC_EXTRA_ARGS) \
		ARCHOPTS=-fuse-ld=mold \
		LDOPTS="$(MAME_SRC_THINLTO_LDOPTS)" \
		OPENMP=0 \
		AR="$(HOST_DIR)/bin/llvm-ar" \
		CC="$(HOST_DIR)/bin/ccache $(HOST_DIR)/bin/clang" \
		CXX="$(HOST_DIR)/bin/ccache $(HOST_DIR)/bin/clang++" \
		LD="$(TARGET_LD)" \
		OPTIMIZE=2 LTO=1 OPT_FLAGS=$(BR2_TARGET_OPTIMIZATION)
endef

define LIBRETRO_MAME_SRC_INSTALL_TARGET_CMDS
	rm -rf $(LIBRETRO_MAME_SRC_DIST_DIR)
	$(INSTALL) -d $(LIBRETRO_MAME_SRC_DIST_DIR)/usr/lib/libretro
	$(INSTALL) -d $(LIBRETRO_MAME_SRC_DIST_DIR)/usr/bin/mame
	$(INSTALL) -D $(@D)/mame_libretro.so $(LIBRETRO_MAME_SRC_DIST_DIR)/usr/lib/libretro/mame_libretro.so
	$(HOST_DIR)/bin/llvm-strip $(LIBRETRO_MAME_SRC_DIST_DIR)/usr/lib/libretro/mame_libretro.so
	cp -r $(@D)/hash $(LIBRETRO_MAME_SRC_DIST_DIR)/usr/bin/mame/

	# Pack (root-owned, streamed straight into xz) and publish
	set -o pipefail; \
	$(TAR) -C $(LIBRETRO_MAME_SRC_DIST_DIR) --owner=0 --group=0 --numeric-owner -cf - . | \
		xz -T0 -7 -v > $(@D)/$(LIBRETRO_MAME_SRC_TARBALL)
	mv $(@D)/$(LIBRETRO_MAME_SRC_TARBALL) /mnt/smb/
	rm -rf $(LIBRETRO_MAME_SRC_DIST_DIR)
endef

$(eval $(generic-package))
