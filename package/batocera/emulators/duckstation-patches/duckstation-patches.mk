################################################################################
#
# duckstation-patches
#
################################################################################
# Version: Commits on Dec 27, 2026
DUCKSTATION_PATCHES_VERSION = 0e491ff3df7c98a2099369f4a35d09d83fb95175
DUCKSTATION_PATCHES_SITE = $(call github,duckstation,chtdb,$(DUCKSTATION_PATCHES_VERSION))
DUCKSTATION_PATCHES_LICENSE = MIT (scripts), copyright of the original authors (cheats and patches)
DUCKSTATION_PATCHES_LICENSE_FILES = LICENSE
DUCKSTATION_PATCHES_DEPENDENCIES = host-zip

# Upstream only publishes a rolling "latest" release, so pack the archives from
# a fixed commit. The sorted list, -X and UTC keep them reproducible.
define DUCKSTATION_PATCHES_BUILD_CMDS
	rm -f $(@D)/cheats.zip $(@D)/patches.zip
	cd $(@D)/cheats && find . -type f | LC_ALL=C sort | TZ=UTC $(HOST_DIR)/bin/zip -q -X -D $(@D)/cheats.zip -@
	cd $(@D)/patches && find . -type f | LC_ALL=C sort | TZ=UTC $(HOST_DIR)/bin/zip -q -X -D $(@D)/patches.zip -@
endef

# duckstation links these into its resources folder, which it recreates on install
define DUCKSTATION_PATCHES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/duckstation $(@D)/cheats.zip $(@D)/patches.zip
endef

$(eval $(generic-package))
