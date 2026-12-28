################################################################################
#
# libretro-vircon32
#
################################################################################
# Version: Commits on Oct 25, 2026
LIBRETRO_VIRCON32_VERSION = 8b4ff35efb0f3a4c2599fa85ec0e588713f83182
LIBRETRO_VIRCON32_SITE = $(call github,vircon32,vircon32-libretro,$(LIBRETRO_VIRCON32_VERSION))
LIBRETRO_VIRCON32_LICENSE = BSD
LIBRETRO_VIRCON32_EMULATOR_INFO = vircon32.libretro.core.yml

LIBRETRO_VIRCON32_SUPPORTS_IN_SOURCE_BUILD = NO

ifeq ($(BR2_x86_64),y)
LIBRETRO_VIRCON32_CONF_OPTS += -DENABLE_OPENGLES2=OFF
LIBRETRO_VIRCON32_CONF_OPTS += -DENABLE_OPENGLES3=OFF
else ifeq ($(BR2_PACKAGE_BATOCERA_BCM27XX),y)
LIBRETRO_VIRCON32_CONF_OPTS += -DENABLE_OPENGLES3=ON
else
LIBRETRO_VIRCON32_CONF_OPTS += -DENABLE_OPENGLES2=ON
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
LIBRETRO_VIRCON32_DEPENDENCIES += libgl
endif

define LIBRETRO_VIRCON32_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/vircon32_libretro.so	$(TARGET_DIR)/usr/lib/libretro/vircon32_libretro.so
	$(INSTALL) -D $(@D)/Assets/StandardBios.v32					$(TARGET_DIR)/usr/share/batocera/datainit/bios
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
