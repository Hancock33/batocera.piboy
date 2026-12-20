################################################################################
#
# aelightgun
#
################################################################################
# Version: Commits on Aug 17, 2024
AELIGHTGUN_VERSION = 1
AELIGHTGUN_SOURCE =
AELIGHTGUN_LICENSE = GPL

define AELIGHTGUN_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(AELIGHTGUN_PKGDIR)/99-aelightgun.rules $(TARGET_DIR)/etc/udev/rules.d/99-aelightgun.rules
	$(INSTALL) -D -m 0755 $(AELIGHTGUN_PKGDIR)/virtual-aelightgun-add $(TARGET_DIR)/usr/bin/virtual-aelightgun-add
endef

$(eval $(generic-package))
