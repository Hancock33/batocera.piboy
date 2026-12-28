################################################################################
#
# openlara
#
################################################################################
# Version: Commits on Dec 26, 2026
OPENLARA_VERSION = ccfe2502f32e33a4b85c2e6bf5a830714065322e
OPENLARA_SITE = $(call github,XProger,OpenLara,$(OPENLARA_VERSION))
OPENLARA_LICENSE = BSD-2-Clause
OPENLARA_LICENSE_FILES = LICENSE
OPENLARA_DEPENDENCIES = sdl2
OPENLARA_EMULATOR_INFO = openlara.emulator.yml

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
OPENLARA_DEPENDENCIES += libgl
endif

define OPENLARA_BUILD_CMDS
	$(TARGET_CXX) -D_SDL2_OPENGL -std=c++11 `$(PKG_CONFIG_HOST_BINARY) sdl2 --cflags` $(TARGET_OPTIMIZATION) -fno-exceptions -fno-rtti -ffunction-sections -fdata-sections \
	$(TARGET_LDFLAGS) -Wl,--gc-sections -DNDEBUG -D__SDL2__ $(@D)/src/platform/sdl2/main.cpp $(@D)/src/libs/stb_vorbis/stb_vorbis.c $(@D)/src/libs/minimp3/minimp3.cpp \
	$(@D)/src/libs/tinf/tinflate.c -I$(@D)/src/ -o $(@D)/OpenLara `$(PKG_CONFIG_HOST_BINARY) sdl2 --libs` -lGL -lm -lrt -lpthread
endef

define OPENLARA_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/OpenLara $(TARGET_DIR)/usr/bin
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
