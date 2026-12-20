################################################################################
#
# libretro-gearboy
#
################################################################################
# Version: Commits on Dec 20, 2026
LIBRETRO_GEARBOY_VERSION = 9eae118e30eb61e5aa7c554f3e99dfc407fe6cfe
LIBRETRO_GEARBOY_SITE = $(call github,drhelius,Gearboy,$(LIBRETRO_GEARBOY_VERSION))
LIBRETRO_GEARBOY_LICENSE = GPL-3.0
LIBRETRO_GEARBOY_EMULATOR_INFO = gearboy.libretro.core.yml

define LIBRETRO_GEARBOY_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/platforms/libretro/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C \
		$(@D)/platforms/libretro -f Makefile platform="unix"
endef

define LIBRETRO_GEARBOY_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/platforms/libretro/gearboy_libretro.so $(TARGET_DIR)/usr/lib/libretro/gearboy_libretro.so
	$(INSTALL) -D $(@D)/platforms/libretro/gearboy_libretro.info $(TARGET_DIR)/usr/share/libretro/info/gearboy_libretro.info
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
