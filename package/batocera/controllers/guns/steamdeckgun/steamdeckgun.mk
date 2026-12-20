################################################################################
#
# steamdeckgun
#
################################################################################
# Version: Commits on Aug 17, 2024
STEAMDECKGUN_VERSION = 1.0
STEAMDECKGUN_SOURCE =
STEAMDECKGUN_LICENSE = GPL

define STEAMDECKGUN_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(STEAMDECKGUN_PKGDIR)/99-steamdeckgun.rules $(TARGET_DIR)/etc/udev/rules.d/99-steamdeckgun.rules
	$(INSTALL) -D -m 0755 $(STEAMDECKGUN_PKGDIR)/steamdeckgun-add $(TARGET_DIR)/usr/bin/steamdeckgun-add
	$(INSTALL) -D -m 0755 $(STEAMDECKGUN_PKGDIR)/steamdeckgun-remap $(TARGET_DIR)/usr/bin/steamdeckgun-remap
endef

$(eval $(generic-package))
