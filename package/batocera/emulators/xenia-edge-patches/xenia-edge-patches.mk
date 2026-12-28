################################################################################
#
# xenia-edge-patches
#
################################################################################
# Version: Commits on Dec 23, 2026
XENIA_EDGE_PATCHES_VERSION = d8d5817a7ab6972664eb99cefea566d2357799a8
XENIA_EDGE_PATCHES_SITE = $(call github,xenia-canary,game-patches,$(XENIA_EDGE_PATCHES_VERSION))

XENIA_EDGE_PATCHES_INSTALL_STAGING = YES
XENIA_EDGE_PATCHES_INSTALL_TARGET = NO

# xenia-edge builds these into its binary
define XENIA_EDGE_PATCHES_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 -t $(STAGING_DIR)/usr/share/xenia-edge/patches $(@D)/patches/*.toml
endef

$(eval $(generic-package))
