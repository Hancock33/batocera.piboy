################################################################################
#
# x360db
#
################################################################################
# Version: Commits on Nov 5, 2026
X360DB_VERSION = 3a673638ca22bd78a4768f3d7730dceb40e9ec32
X360DB_SOURCE = x360db-$(X360DB_VERSION).json
# The repository is over 600 MB, so only get games.json. The ? lets the saved
# file have the version in its name.
X360DB_SITE = https://raw.githubusercontent.com/xenia-manager/x360db/$(X360DB_VERSION)/games.json?
X360DB_INSTALL_STAGING = YES
X360DB_INSTALL_TARGET = NO

define X360DB_EXTRACT_CMDS
	$(INSTALL) -D -m 0644 $(X360DB_DL_DIR)/$(X360DB_SOURCE) $(@D)/games.json
endef

# xenia-edge builds this into its binary
define X360DB_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 $(@D)/games.json $(STAGING_DIR)/usr/share/x360db/games.json
endef

$(eval $(generic-package))
