################################################################################
#
# libretro-uae4arm
#
################################################################################
# Version: Commits on Sept 06, 2026
LIBRETRO_UAE4ARM_VERSION = fc1cb90afd6b5c6d9bb933d111c4c99c90f37688
LIBRETRO_UAE4ARM_SITE = $(call github,chips-fr,uae4arm-rpi,$(LIBRETRO_UAE4ARM_VERSION))
LIBRETRO_UAE4ARM_LICENSE = GPL-2.0
LIBRETRO_UAE4ARM_DEPENDENCIES = flac mpg123 zlib
LIBRETRO_UAE4ARM_EMULATOR_INFO = uae4arm.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2836),y)
LIBRETRO_UAE4ARM_PLATFORM = rpi2
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
LIBRETRO_UAE4ARM_PLATFORM = rpi3-aarch64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
LIBRETRO_UAE4ARM_PLATFORM = rpi4-aarch64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
LIBRETRO_UAE4ARM_PLATFORM = rpi5
else ifeq ($(BR2_aarch64),y)
LIBRETRO_UAE4ARM_PLATFORM = unix aarch64
else
LIBRETRO_UAE4ARM_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)
endif

# clang rejects code that gcc accepts with -fpermissive: a thread function with
# the wrong return type, and the CDTV SRAM settings in the wrong struct field.
# The sources have CRLF line endings, so use sed instead of a patch.
define LIBRETRO_UAE4ARM_FIX_CLANG_BUILD
	$(SED) 's/^static int \*cdda_play_func/static int cdda_play_func/' $(@D)/src/blkdev_cdimage.cpp
	$(SED) '/_T("cdtvsram")/,/cdtvsram_settings/{/0, 0, 0, false, NULL,/d;s/false, 0, cdtvsram_settings/cdtvsram_settings/}' \
		$(@D)/src/expansion.cpp
endef
LIBRETRO_UAE4ARM_POST_PATCH_HOOKS += LIBRETRO_UAE4ARM_FIX_CLANG_BUILD

define LIBRETRO_UAE4ARM_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile.libretro
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX) -Wno-c++11-narrowing" CC="$(TARGET_CC)" -C $(@D)/ -f Makefile.libretro platform="$(LIBRETRO_UAE4ARM_PLATFORM)"
endef

define LIBRETRO_UAE4ARM_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/uae4arm_libretro.so $(TARGET_DIR)/usr/lib/libretro/uae4arm_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
