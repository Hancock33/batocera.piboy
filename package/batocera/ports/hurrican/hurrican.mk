################################################################################
#
# hurrican
#
################################################################################
# Version: Commits on Dec 31, 2025
HURRICAN_VERSION = 0d91d1f2d40f38d21e7f41afc01369ee55649fb6
HURRICAN_SITE = https://github.com/HurricanGame/Hurrican.git
HURRICAN_SITE_METHOD = git
HURRICAN_GIT_SUBMODULES = YES
HURRICAN_LICENSE = GPL-2.0
HURRICAN_DEPENDENCIES = libepoxy libopenmpt sdl2 sdl2_image sdl2_mixer
HURRICAN_EMULATOR_INFO = hurrican.emulator.yml

HURRICAN_SUPPORTS_IN_SOURCE_BUILD = NO
HURRICAN_SUBDIR = Hurrican

HURRICAN_CONF_OPTS += -DRENDERER=GLES2

define HURRICAN_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/hurrican/
	$(INSTALL) -m 0755 -D $(@D)/Hurrican/buildroot-build/hurrican $(TARGET_DIR)/usr/bin/hurrican
	cp -avr $(@D)/Hurrican/data $(TARGET_DIR)/usr/share/hurrican/
	cp -avr $(@D)/Hurrican/lang $(TARGET_DIR)/usr/share/hurrican/
	rm -rf $(TARGET_DIR)/usr/share/hurrican/data/textures/pvr
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/hurrican
	cp -a  $(HURRICAN_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/hurrican/
	# evmap config
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/evmapy $(HURRICAN_PKGDIR)/hurrican.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
