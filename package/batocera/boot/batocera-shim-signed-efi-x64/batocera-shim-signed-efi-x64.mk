################################################################################
#
# batocera-shim-signed-efi-x64
#
################################################################################
# Version: Commits on Jun 27, 2026
BATOCERA_SHIM_SIGNED_EFI_X64_VERSION = 1.51~1+deb13u1+16.1-2~deb13u1
BATOCERA_SHIM_SIGNED_EFI_X64_SOURCE = shim-signed_$(BATOCERA_SHIM_SIGNED_EFI_X64_VERSION)_amd64.deb
BATOCERA_SHIM_SIGNED_EFI_X64_SITE = https://snapshot.debian.org/archive/debian/20260627T023159Z/pool/main/s/shim-signed
BATOCERA_SHIM_SIGNED_EFI_X64_LICENSE = BSD-2-Clause

# the shim only trusts a MokManager signed by the same vendor, bump both together
BATOCERA_SHIM_SIGNED_EFI_X64_HELPERS_VERSION = 1+16.1+2~deb13u1
BATOCERA_SHIM_SIGNED_EFI_X64_HELPERS_SOURCE = shim-helpers-amd64-signed_$(BATOCERA_SHIM_SIGNED_EFI_X64_HELPERS_VERSION)_amd64.deb
BATOCERA_SHIM_SIGNED_EFI_X64_EXTRA_DOWNLOADS = https://snapshot.debian.org/archive/debian/20260627T023159Z/pool/main/s/shim-helpers-amd64-signed/$(BATOCERA_SHIM_SIGNED_EFI_X64_HELPERS_SOURCE)

BATOCERA_SHIM_SIGNED_EFI_X64_INSTALL_IMAGES = YES

define BATOCERA_SHIM_SIGNED_EFI_X64_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/shim-signed $(@D)/shim-helpers
	dpkg-deb -R $(BATOCERA_SHIM_SIGNED_EFI_X64_DL_DIR)/$(BATOCERA_SHIM_SIGNED_EFI_X64_SOURCE) $(@D)/shim-signed
	dpkg-deb -R $(BATOCERA_SHIM_SIGNED_EFI_X64_DL_DIR)/$(BATOCERA_SHIM_SIGNED_EFI_X64_HELPERS_SOURCE) $(@D)/shim-helpers
endef

define BATOCERA_SHIM_SIGNED_EFI_X64_BUILD_CMDS
endef

define BATOCERA_SHIM_SIGNED_EFI_X64_INSTALL_IMAGES_CMDS

	$(INSTALL) -D -m 0644 $(@D)/shim-helpers/usr/lib/shim/fbx64.efi.signed $(BINARIES_DIR)/shim-signed/fbx64.efi
	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/shimx64.efi.signed $(BINARIES_DIR)/shim-signed/shimx64.efi
	$(INSTALL) -D -m 0644 $(@D)/shim-helpers/usr/lib/shim/mmx64.efi.signed $(BINARIES_DIR)/shim-signed/mmx64.efi
endef

$(eval $(generic-package))
