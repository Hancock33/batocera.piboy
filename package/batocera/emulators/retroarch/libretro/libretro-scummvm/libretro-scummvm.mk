################################################################################
#
# libretro-scummvm
#
################################################################################
# Version: Commits on Oct 10, 2026
LIBRETRO_SCUMMVM_VERSION = v2026.4.0
LIBRETRO_SCUMMVM_SOURCE = scummvm-$(LIBRETRO_SCUMMVM_VERSION).tar.gz
LIBRETRO_SCUMMVM_SITE = $(call github,scummvm,scummvm,$(LIBRETRO_SCUMMVM_VERSION))
LIBRETRO_SCUMMVM_LICENSE = GPL-2.0
LIBRETRO_SCUMMVM_DEPENDENCIES = faad2 flac freetype giflib jpeg libfribidi libmad
LIBRETRO_SCUMMVM_DEPENDENCIES += libmpeg2 libogg libpng libtheora libvorbis zlib
LIBRETRO_SCUMMVM_EMULATOR_INFO = scummvm.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2836),y)
LIBRETRO_SCUMMVM_PLATFORM = rpi2
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
LIBRETRO_SCUMMVM_PLATFORM = rpi3_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
LIBRETRO_SCUMMVM_PLATFORM = rpi4_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
LIBRETRO_SCUMMVM_PLATFORM = rpi5_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_S812),y)
LIBRETRO_SCUMMVM_PLATFORM = armv cortexa9 neon hardfloat
else ifeq ($(BR2_aarch64),y)
LIBRETRO_SCUMMVM_PLATFORM = unix
LIBRETRO_SCUMMVM_MAKE_OPTS += TARGET_64BIT=1
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
LIBRETRO_SCUMMVM_PLATFORM = unix
LIBRETRO_SCUMMVM_MAKE_OPTS += TARGET_64BIT=1
else
LIBRETRO_SCUMMVM_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)
endif

# match the retroarch GL flavour, a desktop GL context request fails on GLES builds
ifneq ($(BR2_x86_64),y)
ifeq ($(BR2_PACKAGE_BATOCERA_GLES3)$(BR2_PACKAGE_BATOCERA_GLES2),y)
LIBRETRO_SCUMMVM_MAKE_OPTS += FORCE_OPENGLES2=1
endif
endif

LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_FLAC=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_faad=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_freetype=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_fribidi=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_gif=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_jpeg=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_mad=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_mpeg2=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_png=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_theora=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_vorbis=1
LIBRETRO_SCUMMVM_MAKE_OPTS += USE_SYSTEM_z=1

# Commits from backends/platform/libretro/dependencies.mk
LIBRETRO_SCUMMVM_LIBRETRO_DEPS_VERSION = bab7d258c451c0e7cba4b6a79f1b062c13efff38
LIBRETRO_SCUMMVM_LIBRETRO_DEPS_SOURCE = libretro-deps-$(LIBRETRO_SCUMMVM_LIBRETRO_DEPS_VERSION).tar.gz
LIBRETRO_SCUMMVM_LIBRETRO_COMMON_VERSION = 879c8d507b0b52e77e27d759239c2b5df1e26dfd
LIBRETRO_SCUMMVM_LIBRETRO_COMMON_SOURCE = libretro-common-$(LIBRETRO_SCUMMVM_LIBRETRO_COMMON_VERSION).tar.gz
LIBRETRO_SCUMMVM_EXTRA_DOWNLOADS += $(call github,libretro,libretro-deps,$(LIBRETRO_SCUMMVM_LIBRETRO_DEPS_VERSION))/$(LIBRETRO_SCUMMVM_LIBRETRO_DEPS_SOURCE)
LIBRETRO_SCUMMVM_EXTRA_DOWNLOADS += $(call github,libretro,libretro-common,$(LIBRETRO_SCUMMVM_LIBRETRO_COMMON_VERSION))/$(LIBRETRO_SCUMMVM_LIBRETRO_COMMON_SOURCE)

# $(1): dependency name, $(2): commit, $(3): archive
define LIBRETRO_SCUMMVM_EXTRACT_DEP
	if ! grep -qE "^DEPS_COMMIT_$(1) +:= $(2)$$" $(@D)/backends/platform/libretro/dependencies.mk; then \
		echo "scummvm wants another $(1) commit, update libretro-scummvm.mk to match"; \
		exit 1; \
	fi
	$(INSTALL) -d $(@D)/backends/platform/libretro/deps/$(1)
	$(TAR) -xzf $(LIBRETRO_SCUMMVM_DL_DIR)/$(3) -C $(@D)/backends/platform/libretro/deps/$(1) --strip-components=1
endef

# configure_submodules.sh replaces any folder that is not a git checkout, so make it only report success
define LIBRETRO_SCUMMVM_EXTRACT_DEPS
	$(call LIBRETRO_SCUMMVM_EXTRACT_DEP,libretro-deps,$(LIBRETRO_SCUMMVM_LIBRETRO_DEPS_VERSION),$(LIBRETRO_SCUMMVM_LIBRETRO_DEPS_SOURCE))
	$(call LIBRETRO_SCUMMVM_EXTRACT_DEP,libretro-common,$(LIBRETRO_SCUMMVM_LIBRETRO_COMMON_VERSION),$(LIBRETRO_SCUMMVM_LIBRETRO_COMMON_SOURCE))
	$(SED) '2i echo 0; exit 0' $(@D)/backends/platform/libretro/scripts/configure_submodules.sh
endef
LIBRETRO_SCUMMVM_POST_EXTRACT_HOOKS += LIBRETRO_SCUMMVM_EXTRACT_DEPS

define LIBRETRO_SCUMMVM_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/backends/platform/libretro/Makefile
	$(TARGET_CONFIGURE_OPTS) LIBS="-lvorbisfile" \
		$(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/backends/platform/libretro \
	platform="$(LIBRETRO_SCUMMVM_PLATFORM)" $(LIBRETRO_SCUMMVM_MAKE_OPTS) all
endef

define LIBRETRO_SCUMMVM_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/backends/platform/libretro/scummvm_libretro.so   $(TARGET_DIR)/usr/lib/libretro/scummvm_libretro.so
	$(INSTALL) -D $(@D)/backends/platform/libretro/scummvm_libretro.info $(TARGET_DIR)/usr/share/libretro/info/scummvm_libretro.info
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
