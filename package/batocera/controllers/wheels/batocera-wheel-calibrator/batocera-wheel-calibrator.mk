################################################################################
#
# batocera-wheel-calibrator
#
################################################################################
# Version: Commits on Aug 17, 2024
BATOCERA_WHEEL_CALIBRATOR_VERSION = 1
BATOCERA_WHEEL_CALIBRATOR_SOURCE =
BATOCERA_WHEEL_CALIBRATOR_LICENSE = GPL

define BATOCERA_WHEEL_CALIBRATOR_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(BATOCERA_WHEEL_CALIBRATOR_PKGDIR)/batocera-wheel-calibrator $(TARGET_DIR)/usr/bin/batocera-wheel-calibrator
endef

$(eval $(generic-package))
