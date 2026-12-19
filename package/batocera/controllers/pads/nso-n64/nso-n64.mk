################################################################################
#
# nso-n64
#
################################################################################
# Version: Commits on Aug 17, 2024
NSO_N64_VERSION = 1
NSO_N64_SOURCE =
NSO_N64_LICENSE = GPL

define NSO_N64_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(NSO_N64_PKGDIR)/99-nso-n64-joystick.rules $(TARGET_DIR)/etc/udev/rules.d/99-nso-n64-joystick.rules
	$(INSTALL) -D -m 0755 $(NSO_N64_PKGDIR)/nso-n64-calibration.sh $(TARGET_DIR)/usr/bin/nso-n64-calibration.sh
endef

$(eval $(generic-package))
