################################################################################
#
# anbernic-gpio-pad
#
################################################################################
# Version: Commits on Sep 26, 2026
ANBERNIC_GPIO_PAD_VERSION = 1.5
ANBERNIC_GPIO_PAD_SOURCE =
ANBERNIC_GPIO_PAD_LICENSE = GPL

define ANBERNIC_GPIO_PAD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(ANBERNIC_GPIO_PAD_PKGDIR)/99-anbernic-gpio-pad.rules $(TARGET_DIR)/etc/udev/rules.d/99-anbernic-gpio-pad.rules
	$(INSTALL) -D -m 0755 $(ANBERNIC_GPIO_PAD_PKGDIR)/anbernic-gpio-pad-add $(TARGET_DIR)/usr/bin/anbernic-gpio-pad-add
endef

$(eval $(generic-package))
