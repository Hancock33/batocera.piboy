################################################################################
#
# cdogs
#
################################################################################
# Version: Commits on Oct 16, 2026
CDOGS_VERSION = 2.5.0
CDOGS_SITE = $(call github,cxong,cdogs-sdl,$(CDOGS_VERSION))
CDOGS_LICENSE = GPL-2.0
CDOGS_DEPENDENCIES = enet sdl2 sdl2_image sdl2_mixer
CDOGS_EMULATOR_INFO = cdogs.emulator.yml

CDOGS_SUPPORTS_IN_SOURCE_BUILD = NO

define CDOGS_FIX_SDL2MAIN
	$(SED) s+"SDL2_image::SDL2_image"+"-lSDL2_image"+ $(@D)/src/cdogs/CMakeLists.txt
	$(SED) s+"SDL2_mixer::SDL2_mixer"+"-lSDL2_mixer"+ $(@D)/src/cdogs/CMakeLists.txt
	$(SED) s+"SDL2_image::SDL2_image"+"-lSDL2_image"+ $(@D)/src/tests/CMakeLists.txt
endef

CDOGS_PRE_CONFIGURE_HOOKS += CDOGS_FIX_SDL2MAIN

CDOGS_CONF_OPTS += -DCDOGS_DATA_DIR=/usr/share/cdogs/
CDOGS_CONF_OPTS += -DBUILD_EDITOR=OFF
CDOGS_CONF_OPTS += -DUSE_SHARED_ENET=ON
CDOGS_CONF_OPTS += -DBUILD_TESTING=OFF

define CDOGS_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/src/cdogs-sdl $(TARGET_DIR)/usr/bin/cdogs
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/cdogs
	rm -rf $(TARGET_DIR)/usr/share/cdogs
	$(INSTALL) -d $(TARGET_DIR)/usr/share/cdogs
	cp -pa $(@D)/data	  $(TARGET_DIR)/usr/share/cdogs
	cp -pa $(@D)/dogfights $(TARGET_DIR)/usr/share/cdogs
	cp -pa $(@D)/graphics  $(TARGET_DIR)/usr/share/cdogs
	cp -pa $(@D)/missions  $(TARGET_DIR)/usr/share/cdogs
	cp -pa $(@D)/music	 $(TARGET_DIR)/usr/share/cdogs
	cp -pa $(@D)/sounds	$(TARGET_DIR)/usr/share/cdogs
	cp -a  $(CDOGS_PKGDIR)/media/*	$(TARGET_DIR)/usr/share/emulationstation/ports/cdogs/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
