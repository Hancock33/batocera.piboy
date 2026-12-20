################################################################################
#
# lexaloffle-pico8
#
################################################################################
# Version: Commits on Jul 02, 2021
LEXALOFFLE_PICO8_VERSION = 0.1
LEXALOFFLE_PICO8_SOURCE =
LEXALOFFLE_PICO8_LICENSE = PROPRIETARY

define LEXALOFFLE_PICO8_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(LEXALOFFLE_PICO8_PKGDIR)/pico8.keys
endef

$(eval $(generic-package))
