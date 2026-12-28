################################################################################
#
# pcsx2x6-patches
#
################################################################################
# Version: Commits on Sept 01, 2026
PCSX2X6_PATCHES_VERSION = 940ecc4c2e7ee3bc6a7a9ca55be576775871b5fe
PCSX2X6_PATCHES_SITE = $(call github,PS2Homebrew-arcade,pcsx2x6_patches,$(PCSX2X6_PATCHES_VERSION))
PCSX2X6_PATCHES_DEPENDENCIES = host-zip

# Upstream only publishes a rolling "latest" release, so pack patches.zip from
# a fixed commit. The sorted list, -X and UTC keep the archive reproducible.
define PCSX2X6_PATCHES_BUILD_CMDS
	rm -f $(@D)/patches.zip
	cd $(@D)/patches && find . -type f | LC_ALL=C sort | TZ=UTC $(HOST_DIR)/bin/zip -q -X -D $(@D)/patches.zip -@
endef

define PCSX2X6_PATCHES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/patches.zip $(TARGET_DIR)/usr/share/batocera/datainit/bios/namco2x6/patches.zip
endef

$(eval $(generic-package))
