################################################################################
#
# xgunner-lightguns
#
################################################################################
# Version: Commits on Jan 30, 2025
XGUNNER_LIGHTGUNS_VERSION = 1
XGUNNER_LIGHTGUNS_SOURCE =
XGUNNER_LIGHTGUNS_LICENSE = GPL

define XGUNNER_LIGHTGUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(XGUNNER_LIGHTGUNS_PKGDIR)/99-xgunner-lightguns.rules $(TARGET_DIR)/etc/udev/rules.d/99-xgunner-lightguns.rules
	$(INSTALL) -D -m 0755 $(XGUNNER_LIGHTGUNS_PKGDIR)/xgunner-lightguns-add $(TARGET_DIR)/usr/bin/xgunner-lightguns-add
endef

$(eval $(generic-package))
