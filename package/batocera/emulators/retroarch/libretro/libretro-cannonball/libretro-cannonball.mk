################################################################################
#
# libretro-cannonball
#
################################################################################
# Version: Commits on Dec 15, 2026
LIBRETRO_CANNONBALL_VERSION = bd35caef6e4d12013f0e694301537e3f17765815
LIBRETRO_CANNONBALL_SITE = $(call github,libretro,cannonball,$(LIBRETRO_CANNONBALL_VERSION))
LIBRETRO_CANNONBALL_LICENSE = Cannonball (non-commercial)
LIBRETRO_CANNONBALL_LICENSE_FILES = docs/license.txt
LIBRETRO_CANNONBALL_EMULATOR_INFO = cannonball.libretro.core.yml

LIBRETRO_CANNONBALL_NON_COMMERCIAL = yes

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_S812),y)
LIBRETRO_CANNONBALL_PLATFORM = armv
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
LIBRETRO_CANNONBALL_PLATFORM = rpi3_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
LIBRETRO_CANNONBALL_PLATFORM = rpi4_64
else ifeq ($(BR2_aarch64),y)
LIBRETRO_CANNONBALL_PLATFORM = unix
else
LIBRETRO_CANNONBALL_PLATFORM = unix
endif

define LIBRETRO_CANNONBALL_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION) --std=c++17|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ -f Makefile platform="$(LIBRETRO_CANNONBALL_PLATFORM)"
endef

define LIBRETRO_CANNONBALL_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/cannonball_libretro.so	$(TARGET_DIR)/usr/lib/libretro/cannonball_libretro.so
	$(INSTALL) -D $(@D)/roms/roms.txt 			$(TARGET_DIR)/usr/share/batocera/datainit/roms/ports/cannonball/roms_needed.txt
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/batocera/datainit/roms/ports/cannonball/res $(@D)/res/*.bin
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
