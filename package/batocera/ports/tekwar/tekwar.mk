################################################################################
#
# tekwar
#
################################################################################
# Version: Commits on Jun 01, 2026
TEKWAR_VERSION = 20260603
TEKWAR_SITE = https://github.com/jonof/jftekwar.git
TEKWAR_SITE_METHOD = git
TEKWAR_GIT_SUBMODULES = YES
TEKWAR_LICENSE = GPL-3.0
TEKWAR_DEPENDENCIES += alsa-lib fluidsynth libvorbis sdl2
TEKWAR_DEPENDENCIES += host-pkgconf
TEKWAR_EMULATOR_INFO = etekwar.emulator.yml

define TEKWAR_BUILD_CMDS
	# Without this a GTK setup window is built in, and opens at each start, when libgtk3 is built first
	$(TARGET_CONFIGURE_OPTS) $(MAKE) WITHOUT_GTK=1 -C $(@D)
endef

define TEKWAR_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(@D)/tekwar -D $(TARGET_DIR)/usr/bin/etekwar
	# make rom path
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/batocera/datainit/roms/ports/etekwar $(@D)/rsrc/*.dat

	# evmap config
	$(INSTALL) -D -m 0644 $(TEKWAR_PKGDIR)/tekwar.keys $(TARGET_DIR)/usr/share/evmapy/etekwar.keys
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
