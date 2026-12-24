################################################################################
#
# clk
#
################################################################################
# Version: Commits on Dec 17, 2026
CLK_VERSION = 2026-12-17
CLK_SITE = https://github.com/TomHarte/CLK
CLK_SITE_METHOD = git
CLK_LICENSE = MIT
CLK_DEPENDENCIES = libgl sdl2 zlib
CLK_EMULATOR_INFO = clk.emulator.yml

define CLK_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/clksignal $(TARGET_DIR)/usr/bin/clksignal
	# evmapy
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(CLK_PKGDIR)/clk.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
