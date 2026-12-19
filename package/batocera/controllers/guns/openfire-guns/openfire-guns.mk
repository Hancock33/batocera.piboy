################################################################################
#
# openfire-guns
#
################################################################################
# Version: Commits on Nov 08, 2024
OPENFIRE_GUNS_VERSION = 1
OPENFIRE_GUNS_SOURCE =
OPENFIRE_GUNS_LICENSE = GPL

define OPENFIRE_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(OPENFIRE_GUNS_PKGDIR)/99-openfire-guns.rules $(TARGET_DIR)/etc/udev/rules.d/99-openfire-guns.rules
	$(INSTALL) -D -m 0755 $(OPENFIRE_GUNS_PKGDIR)/virtual-openfire-add $(TARGET_DIR)/usr/bin/virtual-openfire-add
endef

$(eval $(generic-package))
