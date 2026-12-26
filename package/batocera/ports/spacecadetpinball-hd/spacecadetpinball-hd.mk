################################################################################
#
# spacecadetpinball-hd
#
################################################################################
# Version: Commits on Dec 25, 2026
SPACECADETPINBALL_HD_VERSION = v7.6.2
SPACECADETPINBALL_HD_SITE = $(call github,Abzac,Space-Cadet-HD-Remastered,$(SPACECADETPINBALL_HD_VERSION))
SPACECADETPINBALL_HD_LICENSE = MIT
SPACECADETPINBALL_HD_LICENSE_FILES = LICENSE
SPACECADETPINBALL_HD_DEPENDENCIES = libvorbis sdl2 sdl2_mixer
SPACECADETPINBALL_HD_EMULATOR_INFO = spacecadetpinball.emulator.yml

SPACECADETPINBALL_HD_SUPPORTS_IN_SOURCE_BUILD = NO

# The game looks for its resources next to the executable. The HD artwork and
# the extra music are not in the sources, the user adds them to the roms folder.
define SPACECADETPINBALL_HD_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/datainit/roms/ports/spacecadetpinball
	$(INSTALL) -D -m 0755 $(@D)/bin/SpaceCadetPinball $(TARGET_DIR)/usr/share/spacecadetpinball/SpaceCadetPinball
	$(INSTALL) -D -m 0644 $(@D)/SpaceCadetPinball/Fonts/CabinetUI.otf $(TARGET_DIR)/usr/share/spacecadetpinball/CabinetUI.otf
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/spacecadetpinball/Locales $(@D)/SpaceCadetPinball/Locales/*.xml
	ln -sfn /userdata/roms/ports/spacecadetpinball/HD $(TARGET_DIR)/usr/share/spacecadetpinball/HD
	ln -sfn /userdata/roms/ports/spacecadetpinball/Music $(TARGET_DIR)/usr/share/spacecadetpinball/Music
	ln -sf /usr/share/spacecadetpinball/SpaceCadetPinball $(TARGET_DIR)/usr/bin/SpaceCadetPinball
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(SPACECADETPINBALL_HD_PKGDIR)/spacecadetpinball.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
