################################################################################
#
# batocera-gun-calibrator
#
################################################################################
# Version: Commits on Aug 17, 2024
BATOCERA_GUN_CALIBRATOR_VERSION = 1
BATOCERA_GUN_CALIBRATOR_SOURCE =
BATOCERA_GUN_CALIBRATOR_LICENSE = GPL

define BATOCERA_GUN_CALIBRATOR_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(BATOCERA_GUN_CALIBRATOR_PKGDIR)/batocera-gun-calibrator $(TARGET_DIR)/usr/bin/batocera-gun-calibrator
	$(INSTALL) -D -m 0755 $(BATOCERA_GUN_CALIBRATOR_PKGDIR)/batocera-gun-calibrator-daemon $(TARGET_DIR)/usr/bin/batocera-gun-calibrator-daemon
	$(INSTALL) -D -m 0644 $(BATOCERA_GUN_CALIBRATOR_PKGDIR)/99-gun-calibrator.rules $(TARGET_DIR)/etc/udev/rules.d/99-gun-calibrator.rules

endef

$(eval $(generic-package))
