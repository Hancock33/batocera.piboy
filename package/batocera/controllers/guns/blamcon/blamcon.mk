################################################################################
#
# blamcon
#
################################################################################
# Version: Commits on Aug 17, 2024
BLAMCON_VERSION = 1
BLAMCON_SOURCE =
BLAMCON_LICENSE = GPL

define BLAMCON_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(BLAMCON_PKGDIR)/99-blamcon.rules $(TARGET_DIR)/etc/udev/rules.d/99-blamcon.rules
	$(INSTALL) -D -m 0755 $(BLAMCON_PKGDIR)/virtual-blamcon-add $(TARGET_DIR)/usr/bin/virtual-blamcon-add
endef

$(eval $(generic-package))
