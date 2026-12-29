################################################################################
#
# libretro-vba-m
#
################################################################################
# Version: Commits on Dec 29, 2026
LIBRETRO_VBA_M_VERSION = 7e491028d0f2ec4c9eeea791dc7d70fd1e258350
LIBRETRO_VBA_M_SITE = https://github.com/visualboyadvance-m/visualboyadvance-m
LIBRETRO_VBA_M_SITE_METHOD = git
# No GIT_SUBMODULES: git is only used to avoid a 222MB archive on every version bump
LIBRETRO_VBA_M_LICENSE = GPL-2.0
LIBRETRO_VBA_M_DEPENDENCIES += host-zip
LIBRETRO_VBA_M_EMULATOR_INFO = vba-m.libretro.core.yml

LIBRETRO_VBA_M_CONF_OPTS += -DCOMMITHASH=$(shell echo $(LIBRETRO_VBA_M_VERSION) | cut -c 1-7)
LIBRETRO_VBA_M_CONF_OPTS += -DENABLE_LIBRETRO=ON
LIBRETRO_VBA_M_CONF_OPTS += -DENABLE_SDL=OFF
LIBRETRO_VBA_M_CONF_OPTS += -DENABLE_WX=OFF

define LIBRETRO_VBA_M_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/vbam_libretro.so $(TARGET_DIR)/usr/lib/libretro/vba-m_libretro.so
	$(INSTALL) -D $(@D)/src/libretro/vbam_libretro.info $(TARGET_DIR)/usr/share/libretro/info/vba-m_libretro.info
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
