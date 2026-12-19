################################################################################
#
# libretro-vitaquake3
#
################################################################################
# Version: Commits on Dec 15, 2026
LIBRETRO_VITAQUAKE3_VERSION = bc496cf9aa5c67b8959f811f77aaa28616c596d5
LIBRETRO_VITAQUAKE3_SITE = $(call github,libretro,vitaquake3,$(LIBRETRO_VITAQUAKE3_VERSION))
LIBRETRO_VITAQUAKE3_LICENSE = GPL-2.0
LIBRETRO_VITAQUAKE3_DEPENDENCIES = libgl
LIBRETRO_VITAQUAKE3_EMULATOR_INFO = vitaquake3.libretro.core.yml

define LIBRETRO_VITAQUAKE3_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D) \
		-f Makefile platform="unix"
endef

define LIBRETRO_VITAQUAKE3_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/vitaquake3_libretro.so $(TARGET_DIR)/usr/lib/libretro/vitaquake3_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
