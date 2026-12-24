################################################################################
#
# opentyrian2000
#
################################################################################
# Version: Commits on Feb 22, 2026
OPENTYRIAN2000_VERSION = aad5aca01af139c0b089237c38ef765f7a84355d
OPENTYRIAN2000_SITE = $(call github,KScl,opentyrian2000,$(OPENTYRIAN2000_VERSION))
OPENTYRIAN2000_LICENSE = GPL-2.0
OPENTYRIAN2000_DEPENDENCIES = sdl2 sdl2_net
OPENTYRIAN2000_DEPENDENCIES += host-pkgconf
OPENTYRIAN2000_EMULATOR_INFO = opentyrian.emulator.yml

OPENTYRIAN2000_EXTRA_DOWNLOADS = https://www.camanis.net/tyrian/tyrian2000.zip

define OPENTYRIAN2000_BUILD_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D) TYRIAN_DIR=/usr/share/tyrian2000
endef

define OPENTYRIAN2000_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(@D)/opentyrian2000 -D $(TARGET_DIR)/usr/bin/opentyrian2000
	# download datafiles
	$(UNZIP) -o $(OPENTYRIAN2000_DL_DIR)/tyrian2000.zip -d $(TARGET_DIR)/usr/share
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/opentyrian
	cp -a  $(OPENTYRIAN2000_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/opentyrian/
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(OPENTYRIAN2000_PKGDIR)/opentyrian.keys
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
