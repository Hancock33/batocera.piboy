################################################################################
#
# libretro-opera
#
################################################################################
# Version: Commits on Dec 16, 2026
LIBRETRO_OPERA_VERSION = ad9d717a44076282f059830ddf52f716bbd844d2
LIBRETRO_OPERA_SITE = $(call github,libretro,opera-libretro,$(LIBRETRO_OPERA_VERSION))
LIBRETRO_OPERA_LICENSE = LGPL/Non-commercial
LIBRETRO_OPERA_EMULATOR_INFO = opera.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_XU4),y)
LIBRETRO_OPERA_PLATFORM = unix-odroidxu
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_S922X),y)
LIBRETRO_OPERA_PLATFORM = unix-CortexA73_G12B
else
LIBRETRO_OPERA_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)
endif

# clang needs -flto for the link too, or the linker rejects its LTO objects
define LIBRETRO_OPERA_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION) -flto=auto|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) LDFLAGS="$(TARGET_LDFLAGS) -flto=auto" $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ platform="$(LIBRETRO_OPERA_PLATFORM)" \
		GIT_VERSION="-$(shell echo $(LIBRETRO_OPERA_VERSION) | cut -c 1-7)"
endef

define LIBRETRO_OPERA_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/opera_libretro.so $(TARGET_DIR)/usr/lib/libretro/opera_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
