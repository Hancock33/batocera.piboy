################################################################################
#
# batocera-shim-signed-efi-helpers-ia32
#
################################################################################
# Version: Commits on May 10, 2024
BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_VERSION = 1+15.8+1~deb12u1
BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_SOURCE = shim-helpers-i386-signed_$(BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_VERSION)_i386.deb
BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_SITE = https://snapshot.debian.org/archive/debian/20240510T084353Z/pool/main/s/shim-helpers-i386-signed
BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_LICENSE = BSD-2-Clause

BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_INSTALL_IMAGES = YES

define BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/shim-signed
	dpkg-deb -R $(BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_DL_DIR)/$(BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_SOURCE) $(@D)/shim-signed
endef

define BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_BUILD_CMDS
endef

define BATOCERA_SHIM_SIGNED_EFI_HELPERS_IA32_INSTALL_IMAGES_CMDS

	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/fbia32.efi.signed $(BINARIES_DIR)/shim-signed/fbia32.efi
	$(INSTALL) -D -m 0644 $(@D)/shim-signed/usr/lib/shim/mmia32.efi.signed $(BINARIES_DIR)/shim-signed/mmia32.efi
endef

$(eval $(generic-package))
