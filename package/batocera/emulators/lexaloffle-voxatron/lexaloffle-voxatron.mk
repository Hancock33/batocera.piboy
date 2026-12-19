################################################################################
#
# lexaloffle-voxatron
#
################################################################################
# Version: Commits on Mar 11, 2024
LEXALOFFLE_VOXATRON_VERSION = 0.1
LEXALOFFLE_VOXATRON_SOURCE =
LEXALOFFLE_VOXATRON_LICENSE = PROPRIETARY

define LEXALOFFLE_VOXATRON_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(LEXALOFFLE_VOXATRON_PKGDIR)/voxatron.keys
endef

$(eval $(generic-package))
