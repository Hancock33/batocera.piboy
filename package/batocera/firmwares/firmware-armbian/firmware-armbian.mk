################################################################################
#
# firmware-armbian
#
################################################################################
# Version: Commits on Dec 30, 2026
FIRMWARE_ARMBIAN_VERSION = ee18646cfcc6a33fb9e9a148b754f54762085e0f
FIRMWARE_ARMBIAN_SITE = $(call github,armbian,firmware,$(FIRMWARE_ARMBIAN_VERSION))
FIRMWARE_ARMBIAN_LICENSE = PROPRIETARY

FIRMWARE_ARMBIAN_TARGET_DIR = $(TARGET_DIR)/lib/firmware/

FIRMWARE_ARMBIAN_FILES = $(call qstrip,$(BR2_PACKAGE_FIRMWARE_ARMBIAN_FILES))

ifneq ($(FIRMWARE_ARMBIAN_FILES),)
define FIRMWARE_ARMBIAN_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(FIRMWARE_ARMBIAN_TARGET_DIR)
	cd $(@D) && rsync -a --relative $(FIRMWARE_ARMBIAN_FILES) $(FIRMWARE_ARMBIAN_TARGET_DIR)
endef
else
define FIRMWARE_ARMBIAN_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(FIRMWARE_ARMBIAN_TARGET_DIR)
	rsync -au --checksum --force $(@D)/ $(FIRMWARE_ARMBIAN_TARGET_DIR)/
endef
endif

$(eval $(generic-package))
