################################################################################
#
# dolphinbar-guns
#
################################################################################
# Version: Commits on Aug 17, 2024
DOLPHINBAR_GUNS_VERSION = 1
DOLPHINBAR_GUNS_SOURCE =
DOLPHINBAR_GUNS_LICENSE = GPL

define DOLPHINBAR_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(DOLPHINBAR_GUNS_PKGDIR)/99-dolphinbar.rules $(TARGET_DIR)/etc/udev/rules.d/99-dolphinbar.rules
endef

$(eval $(generic-package))
