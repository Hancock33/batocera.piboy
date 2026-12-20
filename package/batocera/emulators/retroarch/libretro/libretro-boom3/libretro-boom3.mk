################################################################################
#
# libretro-boom3
#
################################################################################
# Version: Commits on Nov 28, 2026
LIBRETRO_BOOM3_VERSION = 3e85f7177229c02151334bb21077aef89b4dbef5
LIBRETRO_BOOM3_SITE = $(call github,libretro,boom3,$(LIBRETRO_BOOM3_VERSION))
LIBRETRO_BOOM3_LICENSE = GPL-3.0
LIBRETRO_BOOM3_EMULATOR_INFO = boom3.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711)$(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
LIBRETRO_BOOM3_DEPENDENCIES += libgles
LIBRETRO_BOOM3_CONF_OPTS += FORCE_GLES=1 GLES_VER=3
else
LIBRETRO_BOOM3_DEPENDENCIES += libgl
endif

define LIBRETRO_BOOM3_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/neo/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/neo \
		-f Makefile platform="unix" $(LIBRETRO_BOOM3_CONF_OPTS)
endef

define LIBRETRO_BOOM3_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/neo/boom3_libretro.so $(TARGET_DIR)/usr/lib/libretro/boom3_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
