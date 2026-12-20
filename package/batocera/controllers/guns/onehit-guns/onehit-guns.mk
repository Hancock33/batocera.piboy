################################################################################
#
# onehit-guns
#
################################################################################
# Version: Commits on Mar 12, 2025
ONEHIT_GUNS_VERSION = 1
ONEHIT_GUNS_SOURCE =
ONEHIT_GUNS_LICENSE = GPL

define ONEHIT_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(ONEHIT_GUNS_PKGDIR)/99-onehit.rules $(TARGET_DIR)/etc/udev/rules.d/99-onehit.rules
	$(INSTALL) -D -m 0755 $(ONEHIT_GUNS_PKGDIR)/onehit-add $(TARGET_DIR)/usr/bin/onehit-add
endef

$(eval $(generic-package))
