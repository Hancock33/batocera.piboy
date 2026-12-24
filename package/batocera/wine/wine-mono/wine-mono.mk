################################################################################
#
# wine-mono
#
################################################################################
# Version: Commits on Aug 13, 2026
WINE_MONO_VERSION = wine-mono-11.3.0
WINE_MONO_SOURCE = $(WINE_MONO_VERSION)-x86.tar.xz
WINE_MONO_SITE = https://github.com/wine-mono/wine-mono/releases/download/$(WINE_MONO_VERSION)
WINE_MONO_LICENSE = GPL-2.0, LGPL-2.1, MIT

define WINE_MONO_INSTALL_TARGET_CMDS
	# Wine only searches the mono folder, wine-proton keeps a link there
	$(INSTALL) -d $(TARGET_DIR)/usr/share/wine/mono
	find $(TARGET_DIR)/usr/share/wine -maxdepth 2 -type d -name 'wine-mono-*' -prune -exec rm -rf {} +
	$(INSTALL) -d $(TARGET_DIR)/usr/share/wine/mono/$(WINE_MONO_VERSION)
	rsync -a --exclude='.*' $(@D)/ $(TARGET_DIR)/usr/share/wine/mono/$(WINE_MONO_VERSION)
endef

$(eval $(generic-package))
