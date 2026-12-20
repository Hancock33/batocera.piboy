################################################################################
#
# wiimote-3rdparty
#
################################################################################
# Version: Commits on Aug 17, 2024
WIIMOTE_3RDPARTY_VERSION = 1
WIIMOTE_3RDPARTY_SOURCE =
WIIMOTE_3RDPARTY_LICENSE = GPL

define WIIMOTE_3RDPARTY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(WIIMOTE_3RDPARTY_PKGDIR)/wiimote3rdPartyConnect $(TARGET_DIR)/usr/bin/wiimote3rdPartyConnect
	$(INSTALL) -D -m 0755 $(WIIMOTE_3RDPARTY_PKGDIR)/wiimote-3rdparty.service $(TARGET_DIR)/usr/share/batocera/services/wiimote3rdparty
endef

$(eval $(generic-package))
