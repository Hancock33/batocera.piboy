################################################################################
#
# uboot-visionfive2
#
################################################################################
# Version: Commits on Oct 16, 2025
UBOOT_VISIONFIVE2_VERSION = 6.0.0
UBOOT_VISIONFIVE2_SOURCE = u-boot-spl.bin.normal.out
UBOOT_VISIONFIVE2_SITE = https://github.com/starfive-tech/VisionFive2/releases/download/JH7110_VF2_6.12_v$(UBOOT_VISIONFIVE2_VERSION)
UBOOT_VISIONFIVE2_LICENSE = GPL-2.0+
UBOOT_VISIONFIVE2_USE_GCC = YES

UBOOT_VISIONFIVE2_EXTRA_DOWNLOADS = visionfive2_fw_payload.img
UBOOT_VISIONFIVE2_INSTALL_IMAGES = YES

define UBOOT_VISIONFIVE2_EXTRACT_CMDS
endef

define UBOOT_VISIONFIVE2_BUILD_CMDS
endef

define UBOOT_VISIONFIVE2_INSTALL_IMAGES_CMDS
	$(INSTALL) -D -m 0644 -t $(BINARIES_DIR)/uboot-visionfive2 $(UBOOT_VISIONFIVE2_DL_DIR)/u-boot-spl.bin.normal.out $(UBOOT_VISIONFIVE2_DL_DIR)/visionfive2_fw_payload.img
endef

$(eval $(generic-package))
