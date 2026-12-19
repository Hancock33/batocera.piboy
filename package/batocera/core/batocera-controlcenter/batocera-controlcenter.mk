################################################################################
#
# batocera-controlcenter
#
################################################################################
# Version: Commits on Nov 24, 2026
BATOCERA_CONTROLCENTER_VERSION = 2.0
BATOCERA_CONTROLCENTER_SOURCE =
BATOCERA_CONTROLCENTER_LICENSE = GPL-3.0
BATOCERA_CONTROLCENTER_DEPENDENCIES = host-gettext host-python3

define BATOCERA_CONTROLCENTER_BUILD_CMDS
	# update translation files
	$(HOST_DIR)/bin/python3 $(BATOCERA_CONTROLCENTER_PKGDIR)/getpot.py $(BATOCERA_CONTROLCENTER_PKGDIR)/controlcenter.xml $(BATOCERA_CONTROLCENTER_PKGDIR)/locales/controlcenter.pot
	$(BATOCERA_CONTROLCENTER_PKGDIR)/updatepo.sh update $(BATOCERA_CONTROLCENTER_PKGDIR)/locales
endef

define BATOCERA_CONTROLCENTER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/batocera/controlcenter $(BATOCERA_CONTROLCENTER_PKGDIR)/images/bato-record.gif $(BATOCERA_CONTROLCENTER_PKGDIR)/controlcenter.xml
	$(INSTALL) -D -m 0755 $(BATOCERA_CONTROLCENTER_PKGDIR)/batocera-controlcenter-toogle.sh $(TARGET_DIR)/usr/bin/batocera-controlcenter
	$(INSTALL) -D -m 0755 $(BATOCERA_CONTROLCENTER_PKGDIR)/batocera-controlcenter-play-time.sh $(TARGET_DIR)/usr/bin/batocera-controlcenter-play-time
	$(INSTALL) -D -m 0755 $(BATOCERA_CONTROLCENTER_PKGDIR)/batocera-controlcenter-music.sh $(TARGET_DIR)/usr/bin/batocera-music
	$(INSTALL) -D -m 0644 $(BATOCERA_CONTROLCENTER_PKGDIR)/ra-icon.png $(TARGET_DIR)/usr/share/batocera/controlcenter/resources/ra-icon.png
	# install translations
	$(BATOCERA_CONTROLCENTER_PKGDIR)/updatepo.sh build $(BATOCERA_CONTROLCENTER_PKGDIR)/locales $(TARGET_DIR)/usr/share/locale
endef

$(eval $(generic-package))
