################################################################################
#
# libretro-melonds-ds
#
################################################################################
# Version: Commits on Sept 27, 2026
LIBRETRO_MELONDS_DS_VERSION = f394adbacb5722ee97c1b37c8064da9a25818310
LIBRETRO_MELONDS_DS_SITE = $(call github,JesseTG,melonds-ds,$(LIBRETRO_MELONDS_DS_VERSION))
LIBRETRO_MELONDS_DS_LICENSE = GPL-2.0
LIBRETRO_MELONDS_DS_DEPENDENCIES = libpcap
LIBRETRO_MELONDS_DS_EMULATOR_INFO = melondsds.libretro.core.yml

LIBRETRO_MELONDS_DS_SUPPORTS_IN_SOURCE_BUILD = NO

LIBRETRO_MELONDS_DS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
LIBRETRO_MELONDS_DS_CONF_OPTS += -DENABLE_LTO=OFF
LIBRETRO_MELONDS_DS_CONF_OPTS += -DENABLE_LTO_RELEASE=OFF

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
LIBRETRO_MELONDS_DS_DEPENDENCIES += libgl
LIBRETRO_MELONDS_DS_CONF_OPTS += -DENABLE_OPENGL=ON
LIBRETRO_MELONDS_DS_CONF_OPTS += -DOPENGL_PROFILE=OpenGL
else
LIBRETRO_MELONDS_DS_CONF_OPTS += -DENABLE_OPENGL=OFF
endif

define LIBRETRO_MELONDS_DS_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/src/libretro/melondsds_libretro.so	$(TARGET_DIR)/usr/lib/libretro/melondsds_libretro.so
	$(INSTALL) -D $(@D)/buildroot-build/melondsds_libretro.info $(TARGET_DIR)/usr/share/libretro/info/melondsds_libretro.info
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
