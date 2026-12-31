################################################################################
#
# libretro-gearlynx
#
################################################################################
# Version: Commits on Dec 31, 2026
LIBRETRO_GEARLYNX_VERSION = 84cbfb86afdcd1ffe3fb6f798e04b6476f2a7b2c
LIBRETRO_GEARLYNX_SITE = $(call github,drhelius,Gearlynx,$(LIBRETRO_GEARLYNX_VERSION))
LIBRETRO_GEARLYNX_LICENSE = GPL-3.0
LIBRETRO_GEARLYNX_EMULATOR_INFO = gearlynx.libretro.core.yml

define LIBRETRO_GEARLYNX_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/platforms/libretro/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C \
		$(@D)/platforms/libretro -f Makefile platform="unix"
endef

define LIBRETRO_GEARLYNX_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/platforms/libretro/gearlynx_libretro.so $(TARGET_DIR)/usr/lib/libretro/gearlynx_libretro.so
	$(INSTALL) -D $(@D)/platforms/libretro/gearlynx_libretro.info $(TARGET_DIR)/usr/share/libretro/info/gearlynx_libretro.info
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
