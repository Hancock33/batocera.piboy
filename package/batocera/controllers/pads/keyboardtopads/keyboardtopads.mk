################################################################################
#
# keyboardtopads
#
################################################################################
# Version: Commits on Oct 05, 2024
KEYBOARDTOPADS_VERSION = 1
KEYBOARDTOPADS_SOURCE =
KEYBOARDTOPADS_LICENSE = GPL

define KEYBOARDTOPADS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(KEYBOARDTOPADS_PKGDIR)/99-keyboardtopads.rules $(TARGET_DIR)/etc/udev/rules.d/99-keyboardtopads.rules
	$(INSTALL) -D -m 0755 $(KEYBOARDTOPADS_PKGDIR)/keyboardToPads.py $(TARGET_DIR)/usr/bin/keyboardToPads
	$(INSTALL) -D -m 0755 $(KEYBOARDTOPADS_PKGDIR)/keyboardToPadsLauncher.sh $(TARGET_DIR)/usr/bin/keyboardToPadsLauncher
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/keyboardToPads/inputs $(KEYBOARDTOPADS_PKGDIR)/inputs/*.yml
endef

$(eval $(generic-package))
