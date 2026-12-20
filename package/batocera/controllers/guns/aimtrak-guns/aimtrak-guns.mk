################################################################################
#
# aimtrak-guns
#
################################################################################
# Version: Commits on Aug 17, 2024
AIMTRAK_GUNS_VERSION = 1
AIMTRAK_GUNS_SOURCE =
AIMTRAK_GUNS_LICENSE = GPL

define AIMTRAK_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(AIMTRAK_GUNS_PKGDIR)/99-Aimtrak_ATRAK.rules $(TARGET_DIR)/etc/udev/rules.d/99-Aimtrak_ATRAK.rules
	$(INSTALL) -D -m 0755 $(AIMTRAK_GUNS_PKGDIR)/aimtrak-add $(TARGET_DIR)/usr/bin/aimtrak-add
endef

$(eval $(generic-package))
