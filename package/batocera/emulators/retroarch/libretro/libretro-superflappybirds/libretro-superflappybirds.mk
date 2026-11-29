################################################################################
#
# libretro-superflappybirds
#
################################################################################
# Version: Commits on Nov 26, 2026
LIBRETRO_SUPERFLAPPYBIRDS_VERSION = a104153aa1fef9751d0acd68a81c09988c44832b
LIBRETRO_SUPERFLAPPYBIRDS_SITE = $(call github,IgniparousTempest,libretro-superflappybirds,$(LIBRETRO_SUPERFLAPPYBIRDS_VERSION))
LIBRETRO_SUPERFLAPPYBIRDS_SUPPORTS_IN_SOURCE_BUILD = NO
LIBRETRO_SUPERFLAPPYBIRDS_LICENSE = GPL-3.0
LIBRETRO_SUPERFLAPPYBIRDS_DEPENDENCIES = retroarch
LIBRETRO_SUPERFLAPPYBIRDS_EMULATOR_INFO = superflappybirds.libretro.core.yml
LIBRETRO_SUPERFLAPPYBIRDS_CONF_OPTS += -DUSE_OpenMP=OFF
LIBRETRO_SUPERFLAPPYBIRDS_CONF_OPTS += -DCMAKE_CXX_COMPILER=$(TARGET_CXX)

define LIBRETRO_SUPERFLAPPYBIRDS_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/emulationstation/ports/superflappybirds

	$(INSTALL) -D $(@D)/buildroot-build/superflappybirds_libretro.so $(TARGET_DIR)/usr/lib/libretro/superflappybirds_libretro.so
	cp -r  $(@D)/resources $(TARGET_DIR)/usr/lib/libretro
	cp -a  $(LIBRETRO_SUPERFLAPPYBIRDS_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/superflappybirds/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
