################################################################################
#
# batocera-shim-signed-efi-ia32
#
################################################################################
# Version: Commits on Jun 27, 2026
BATOCERA_SHIM_SIGNED_EFI_IA32_VERSION = 1.51~1+deb12u1+16.1-2~deb12u1
BATOCERA_SHIM_SIGNED_EFI_IA32_SOURCE = shim-signed_$(BATOCERA_SHIM_SIGNED_EFI_IA32_VERSION)_i386.deb
BATOCERA_SHIM_SIGNED_EFI_IA32_SITE = https://snapshot.debian.org/archive/debian/20260627T023159Z/pool/main/s/shim-signed
BATOCERA_SHIM_SIGNED_EFI_IA32_LICENSE = BSD-2-Clause

BATOCERA_SHIM_SIGNED_EFI_IA32_INSTALL_IMAGES = YES

define BATOCERA_SHIM_SIGNED_EFI_IA32_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/shim-signed
	dpkg-deb -R $(BATOCERA_SHIM_SIGNED_EFI_IA32_DL_DIR)/$(BATOCERA_SHIM_SIGNED_EFI_IA32_SOURCE) $(@D)/shim-signed
endef

define BATOCERA_SHIM_SIGNED_EFI_IA32_BUILD_CMDS
endef

define BATOCERA_SHIM_SIGNED_EFI_IA32_INSTALL_IMAGES_CMDS

	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/shimia32.efi.signed $(BINARIES_DIR)/shim-signed/shimia32.efi
endef

$(eval $(generic-package))
