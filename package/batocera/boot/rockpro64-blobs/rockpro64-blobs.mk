################################################################################
#
# rockpro64-blobs
#
################################################################################
# Version: Commits on Mar 03, 2020
ROCKPRO64_BLOBS_VERSION = 2.0
ROCKPRO64_BLOBS_SITE = $(call github,batocera-linux,rockpro64-blobs,$(ROCKPRO64_BLOBS_VERSION))
ROCKPRO64_BLOBS_LICENSE = GPL-2.0+ (u-boot), PROPRIETARY (Rockchip loader, trust)
# rockpro64-blobs

define ROCKPRO64_BLOBS_INSTALL_TARGET_CMDS
	cp $(@D)/idbloader.img	$(BINARIES_DIR)/idbloader-rockpro64.img
	cp $(@D)/trust.img		$(BINARIES_DIR)/trust-rockpro64.img
	cp $(@D)/uboot.img		$(BINARIES_DIR)/u-boot-rockpro64.bin
endef

$(eval $(generic-package))
