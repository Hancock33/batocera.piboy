################################################################################
#
# retroshooter-guns
#
################################################################################
# Version: Commits on Aug 17, 2024
RETROSHOOTER_GUNS_VERSION = 1
RETROSHOOTER_GUNS_SOURCE =
RETROSHOOTER_GUNS_LICENSE = GPL

define RETROSHOOTER_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(RETROSHOOTER_GUNS_PKGDIR)/99-retroshooter-guns.rules $(TARGET_DIR)/etc/udev/rules.d/99-retroshooter-guns.rules
	$(INSTALL) -D -m 0755 $(RETROSHOOTER_GUNS_PKGDIR)/retroshooter-guns-add $(TARGET_DIR)/usr/bin/retroshooter-guns-add
	$(INSTALL) -D -m 0755 $(RETROSHOOTER_GUNS_PKGDIR)/batocera-retroshooter-calibrator $(TARGET_DIR)/usr/bin/batocera-retroshooter-calibrator
	$(INSTALL) -D -m 0755 $(RETROSHOOTER_GUNS_PKGDIR)/batocera-retroshooter-calibrator-daemon $(TARGET_DIR)/usr/bin/batocera-retroshooter-calibrator-daemon
endef

$(eval $(generic-package))
