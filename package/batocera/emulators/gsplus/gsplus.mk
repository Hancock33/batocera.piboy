################################################################################
#
# gsplus
#
################################################################################
# Version: Commits on Jan 14, 2021
GSPLUS_VERSION = dc1835d62bb485f69faf3fd50a2550629393ee38
GSPLUS_SITE = $(call github,applemu,gsplus,$(GSPLUS_VERSION))
GSPLUS_LICENSE = GPL-2.0
GSPLUS_DEPENDENCIES = freetype libpcap readline sdl2 sdl2_image
GSPLUS_DEPENDENCIES += host-re2c
GSPLUS_EMULATOR_INFO = gsplus.emulator.yml

define GSPLUS_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -D $(@D)/bin/GSplus $(TARGET_DIR)/usr/bin/GSplus
	$(INSTALL) -m 0755 -D $(@D)/bin/libx_readline.so $(TARGET_DIR)/usr/lib/libx_readline.so
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/evmapy $(GSPLUS_PKGDIR)/apple2gs.gsplus.keys
	cd $(TARGET_DIR)/usr/share/evmapy && ln -sf apple2gs.gsplus.keys apple2.gsplus.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
