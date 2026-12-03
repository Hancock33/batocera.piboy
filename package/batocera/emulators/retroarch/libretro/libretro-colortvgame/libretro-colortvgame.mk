################################################################################
#
# libretro-colortvgame
#
################################################################################
# Version: Commits on Dec 03, 2026
LIBRETRO_COLORTVGAME_VERSION = 4720d2ae8f4dc381a2bd4d6ce0402c68873058fc
LIBRETRO_COLORTVGAME_SITE = $(call github,d-cglt,color-tv-game-simulator,$(LIBRETRO_COLORTVGAME_VERSION))
LIBRETRO_COLORTVGAME_LICENSE = MIT
LIBRETRO_COLORTVGAME_LICENSE_FILES = LICENSE
LIBRETRO_COLORTVGAME_SUPPORTS_IN_SOURCE_BUILD = NO
LIBRETRO_COLORTVGAME_DEPENDENCIES = retroarch
LIBRETRO_COLORTVGAME_EMULATOR_INFO = colortvgame.libretro.core.yml

define LIBRETRO_COLORTVGAME_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/buildroot-build colortvgame_libretro
endef

define LIBRETRO_COLORTVGAME_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/colortvgame_libretro.so $(TARGET_DIR)/usr/lib/libretro/colortvgame_libretro.so
	$(INSTALL) -D -m 0644 $(@D)/colortvgame_libretro.info $(TARGET_DIR)/usr/share/libretro/info/colortvgame_libretro.info
	mkdir -p $(TARGET_DIR)/usr/share/batocera/datainit/roms/colortvgame
	cp $(@D)/content/*.ctg $(TARGET_DIR)/usr/share/batocera/datainit/roms/colortvgame/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
