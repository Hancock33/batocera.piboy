################################################################################
#
# prototype
#
################################################################################
# Version: Commits on Jan 11, 2025
PROTOTYPE_VERSION = 80a045a3a3796c3d7506d2e6fdeada5ec3eedf73
PROTOTYPE_SITE = $(call github,ptitSeb,prototype,$(PROTOTYPE_VERSION))
PROTOTYPE_LICENSE = GPL-2.0
PROTOTYPE_DEPENDENCIES = libglvnd sdl2 sdl2_mixer
PROTOTYPE_DEPENDENCIES += host-pkgconf
PROTOTYPE_EMULATOR_INFO = prototype.emulator.yml

define PROTOTYPE_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/prototype
	$(INSTALL) -m 0755 $(@D)/prototype $(TARGET_DIR)/usr/bin/prototype
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/prototype
	touch $(TARGET_DIR)/usr/share/emulationstation/ports/prototype/Prototype.game
	cp -a  $(PROTOTYPE_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/prototype
	# game data
	cp -a $(@D)/Data $(TARGET_DIR)/usr/share/prototype
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(PROTOTYPE_PKGDIR)/prototype.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
