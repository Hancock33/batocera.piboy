################################################################################
#
# gun4ir-guns
#
################################################################################
# Version: Commits on Aug 17, 2024
GUN4IR_GUNS_VERSION = 1
GUN4IR_GUNS_SOURCE =
GUN4IR_GUNS_LICENSE = GPL

define GUN4IR_GUNS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(GUN4IR_GUNS_PKGDIR)/99-gun4ir.rules $(TARGET_DIR)/etc/udev/rules.d/99-gun4ir.rules
	$(INSTALL) -D -m 0755 $(GUN4IR_GUNS_PKGDIR)/virtual-gun4ir-add $(TARGET_DIR)/usr/bin/virtual-gun4ir-add
endef

$(eval $(generic-package))
