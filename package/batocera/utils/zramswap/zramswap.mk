################################################################################
#
# zramswap
#
################################################################################
# Version: Commits on Jan 18, 2024
ZRAMSWAP_VERSION = 0.0.1
ZRAMSWAP_SOURCE =
ZRAMSWAP_SITE =
ZRAMSWAP_LICENSE = LGPL-3.0+

define ZRAMSWAP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(ZRAMSWAP_PKGDIR)/zramswap $(TARGET_DIR)/usr/share/batocera/services/zramswap
	$(INSTALL) -D -m 0755 $(ZRAMSWAP_PKGDIR)/S10zramswap $(TARGET_DIR)/etc/init.d/S10zramswap
endef

$(eval $(generic-package))
