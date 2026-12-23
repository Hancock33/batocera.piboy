################################################################################
#
# libretro-mojozork
#
################################################################################
# Version: Commits on Sept 14, 2026
LIBRETRO_MOJOZORK_VERSION = ff7e00742a00acec8e175ddefb97520fb270df2d
LIBRETRO_MOJOZORK_SITE = $(call github,icculus,mojozork,$(LIBRETRO_MOJOZORK_VERSION))
LIBRETRO_MOJOZORK_LICENSE = Zlib
LIBRETRO_MOJOZORK_EMULATOR_INFO = mojozork.libretro.core.yml

LIBRETRO_MOJOZORK_CONF_OPTS += -DMOJOZORK_LIBRETRO=ON
LIBRETRO_MOJOZORK_CONF_OPTS += -DMOJOZORK_MULTIZORK=OFF
LIBRETRO_MOJOZORK_CONF_OPTS += -DMOJOZORK_SDL3=OFF
LIBRETRO_MOJOZORK_CONF_OPTS += -DMOJOZORK_STANDALONE=OFF

define LIBRETRO_MOJOZORK_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/mojozork_libretro.so	$(TARGET_DIR)/usr/lib/libretro/mojozork_libretro.so
	$(INSTALL) -D $(@D)/mojozork_libretro.info $(TARGET_DIR)/usr/share/libretro/info/mojozork_libretro.info
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
