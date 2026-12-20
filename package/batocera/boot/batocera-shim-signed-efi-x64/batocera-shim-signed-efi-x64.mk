################################################################################
#
# batocera-shim-signed-efi-x64
#
################################################################################
# Version: Commits on Apr 04, 2023
BATOCERA_SHIM_SIGNED_EFI_X64_VERSION = 1.58+15.8-0ubuntu1
BATOCERA_SHIM_SIGNED_EFI_X64_SOURCE = shim-signed_$(BATOCERA_SHIM_SIGNED_EFI_X64_VERSION)_amd64.deb
BATOCERA_SHIM_SIGNED_EFI_X64_SITE = https://launchpad.net/ubuntu/+archive/primary/+files
BATOCERA_SHIM_SIGNED_EFI_X64_LICENSE = BSD-2-Clause

BATOCERA_SHIM_SIGNED_EFI_X64_INSTALL_IMAGES = YES

define BATOCERA_SHIM_SIGNED_EFI_X64_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/shim-signed
	dpkg-deb -R $(BATOCERA_SHIM_SIGNED_EFI_X64_DL_DIR)/$(BATOCERA_SHIM_SIGNED_EFI_X64_SOURCE) $(@D)/shim-signed
endef

define BATOCERA_SHIM_SIGNED_EFI_X64_BUILD_CMDS
endef

define BATOCERA_SHIM_SIGNED_EFI_X64_INSTALL_IMAGES_CMDS

	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/fbx64.efi $(BINARIES_DIR)/shim-signed/fbx64.efi
	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/shimx64.efi.signed.latest $(BINARIES_DIR)/shim-signed/shimx64.efi
	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/mmx64.efi $(BINARIES_DIR)/shim-signed/mmx64.efi
endef

$(eval $(generic-package))
