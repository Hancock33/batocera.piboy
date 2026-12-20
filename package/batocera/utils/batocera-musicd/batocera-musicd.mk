################################################################################
#
# batocera-musicd
#
################################################################################
# Version: Commits on Dec 05, 2026
BATOCERA_MUSICD_VERSION = 1.0
BATOCERA_MUSICD_SOURCE =
BATOCERA_MUSICD_LICENSE = GPL-3.0

define BATOCERA_MUSICD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(BATOCERA_MUSICD_PKGDIR)/batocera-musicd $(TARGET_DIR)/usr/bin/batocera-musicd
	$(INSTALL) -D -m 0755 $(BATOCERA_MUSICD_PKGDIR)/musicd-service $(TARGET_DIR)/usr/share/batocera/services/radio
	$(INSTALL) -D -m 0755 $(BATOCERA_MUSICD_PKGDIR)/musicd-service $(TARGET_DIR)/usr/share/batocera/services/plex
	$(INSTALL) -D -m 0755 $(BATOCERA_MUSICD_PKGDIR)/musicd-service $(TARGET_DIR)/usr/share/batocera/services/jellyfin
	$(INSTALL) -D -m 0755 $(BATOCERA_MUSICD_PKGDIR)/musicd-service $(TARGET_DIR)/usr/share/batocera/services/audius
endef

$(eval $(generic-package))
