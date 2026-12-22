################################################################################
#
# winetricks
#
################################################################################
# Version: Commits on Sept 23, 2026
WINETRICKS_VERSION = cee3f9a8dccb085f0a432dfa27fc5a20064f2700
WINETRICKS_SITE = $(call github,Winetricks,winetricks,$(WINETRICKS_VERSION))
WINETRICKS_LICENSE = LGPL-2.1+
WINETRICKS_LICENSE_FILES = COPYING

define WINETRICKS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/winetricks $(TARGET_DIR)/usr/wine/winetricks
endef

$(eval $(generic-package))
