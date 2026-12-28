################################################################################
#
# pcsx2-patches
#
################################################################################
# Version: Commits on Dec 18, 2026
PCSX2_PATCHES_VERSION = 1b2f9080d45ea626df84b818bcedf23c6edd635b
PCSX2_PATCHES_SITE = $(call github,PCSX2,pcsx2_patches,$(PCSX2_PATCHES_VERSION))
PCSX2_PATCHES_DEPENDENCIES = host-zip

# Upstream only publishes a rolling "latest" release, so pack patches.zip from
# a fixed commit. The sorted list, -X and UTC keep the archive reproducible.
define PCSX2_PATCHES_BUILD_CMDS
	rm -f $(@D)/patches.zip
	cd $(@D)/patches && find . -type f | LC_ALL=C sort | TZ=UTC $(HOST_DIR)/bin/zip -q -X -D $(@D)/patches.zip -@
endef

define PCSX2_PATCHES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/patches.zip $(TARGET_DIR)/usr/share/batocera/datainit/bios/ps2/patches.zip
endef

$(eval $(generic-package))
