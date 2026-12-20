################################################################################
#
# libretro-gong
#
################################################################################
# Version: Commits on Aug 23, 2026
LIBRETRO_GONG_VERSION = 69ef0b69dc542af4c1cf2efcc451dd6c378281b6
LIBRETRO_GONG_SITE = $(call github,libretro,gong,$(LIBRETRO_GONG_VERSION))
LIBRETRO_GONG_LICENSE = GPL-3.0
LIBRETRO_GONG_EMULATOR_INFO = gong.libretro.core.yml

define LIBRETRO_GONG_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile.libretro
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" \
	-C $(@D)/ -f Makefile.libretro platform="unix"
endef

define LIBRETRO_GONG_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/gong
	$(INSTALL) -D $(@D)/gong_libretro.so $(TARGET_DIR)/usr/lib/libretro/gong_libretro.so
	# install media
	cp -a  $(LIBRETRO_GONG_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/gong/
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
