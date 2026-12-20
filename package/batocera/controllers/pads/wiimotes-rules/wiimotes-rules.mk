################################################################################
#
# wiimotes-rules
#
################################################################################
# Version: Commits on Aug 17, 2024
WIIMOTES_RULES_VERSION = 1
WIIMOTES_RULES_SOURCE =
WIIMOTES_RULES_LICENSE = GPL

define WIIMOTES_RULES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(WIIMOTES_RULES_PKGDIR)/99-wiimote.rules $(TARGET_DIR)/etc/udev/rules.d/99-wiimote.rules
	$(INSTALL) -D -m 0755 $(WIIMOTES_RULES_PKGDIR)/virtual-wii-mouse-bar-add $(TARGET_DIR)/usr/bin/virtual-wii-mouse-bar-add
	$(INSTALL) -D -m 0755 $(WIIMOTES_RULES_PKGDIR)/virtual-wii-mouse-bar-remap $(TARGET_DIR)/usr/bin/virtual-wii-mouse-bar-remap
	$(INSTALL) -D -m 0755 $(WIIMOTES_RULES_PKGDIR)/virtual-wii-mouse-bar-joystick-status $(TARGET_DIR)/usr/bin/virtual-wii-mouse-bar-joystick-status
endef

$(eval $(generic-package))
