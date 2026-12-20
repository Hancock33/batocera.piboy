################################################################################
#
# fusion-lightguns
#
################################################################################
# Version: Commits on Aug 17, 2024
FUSION_LIGHTGUNS_VERSION = 1
FUSION_LIGHTGUNS_SOURCE =
FUSION_LIGHTGUNS_LICENSE = GPL

define FUSION_LIGHTGUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(FUSION_LIGHTGUNS_PKGDIR)/99-fusion-lightguns.rules $(TARGET_DIR)/etc/udev/rules.d/99-fusion-lightguns.rules
	$(INSTALL) -D -m 0755 $(FUSION_LIGHTGUNS_PKGDIR)/fusion-lightguns-add $(TARGET_DIR)/usr/bin/fusion-lightguns-add
endef

$(eval $(generic-package))
