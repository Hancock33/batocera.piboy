################################################################################
#
# sdlpop
#
################################################################################
# Version: Commits on Nov 07, 2026
SDLPOP_VERSION = f7be2e939375d369d26e1d10bcdd5ca74d3002a2
SDLPOP_SITE = $(call github,NagyD,SDLPoP,$(SDLPOP_VERSION))
SDLPOP_LICENSE = GPL-3.0
SDLPOP_DEPENDENCIES = sdl2 sdl2_image
SDLPOP_EMULATOR_INFO = sdlpop.emulator.yml

SDLPOP_SUBDIR = src

define SDLPOP_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/SDLPoP
	$(INSTALL) -d $(TARGET_DIR)/usr/share/SDLPoP/cfg
	$(INSTALL) -m 0755 $(@D)/prince -D $(TARGET_DIR)/usr/bin/SDLPoP
	$(INSTALL) -m 0644 -D $(@D)/SDLPoP.ini $(TARGET_DIR)/usr/share/SDLPoP/cfg/SDLPoP.ini
	echo "# Blank cfg file for advanced configuration" > $(TARGET_DIR)/usr/share/SDLPoP/cfg/SDLPoP.cfg
	cp -pr $(@D)/data $(TARGET_DIR)/usr/share/SDLPoP/
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/sdlpop
	cp -a  $(SDLPOP_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/sdlpop/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
