################################################################################
#
# guncon
#
################################################################################
# Version: Commits on Jan 19, 2026
GUNCON_VERSION = 62b2bd266cebf1c3582695e6aed2d34cb6900091
GUNCON_BRANCH = Hysteresis-handling-and-improved-tracking-for-GunCon-2-input
GUNCON_SITE = $(call github,Redemp,guncon2,$(GUNCON_VERSION))
GUNCON_LICENSE = GPL-2.0
GUNCON_LICENSE_FILES = LICENSE

define GUNCON_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(GUNCON_PKGDIR)/99-guncon.rules $(TARGET_DIR)/etc/udev/rules.d/99-guncon.rules
	$(INSTALL) -D -m 0755 $(GUNCON_PKGDIR)/guncon-add $(TARGET_DIR)/usr/bin/guncon-add
	$(INSTALL) -D -m 0755 $(@D)/guncon2_calibrate.sh $(TARGET_DIR)/usr/bin/guncon2_calibrate.sh
	$(INSTALL) -D -m 0755 $(@D)/calibrate.py $(TARGET_DIR)/usr/bin/calibrate.py
endef

$(eval $(kernel-module))
$(eval $(generic-package))
