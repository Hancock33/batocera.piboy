################################################################################
#
# samco-guns
#
################################################################################
# Version: Commits on Aug 17, 2024
SAMCO_GUNS_VERSION = 1
SAMCO_GUNS_SOURCE =
SAMCO_GUNS_LICENSE = GPL

define SAMCO_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(SAMCO_GUNS_PKGDIR)/99-samco-guns.rules $(TARGET_DIR)/etc/udev/rules.d/99-samco-guns.rules
	$(INSTALL) -D -m 0755 $(SAMCO_GUNS_PKGDIR)/virtual-samco-gun-status $(TARGET_DIR)/usr/bin/virtual-samco-gun-status
endef

$(eval $(generic-package))
