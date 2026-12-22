################################################################################
#
# firmware-armbian
#
################################################################################
# Version: Commits on Dec 22, 2026
FIRMWARE_ARMBIAN_VERSION = 23b70268dc07e13a7ed4a38c5bf4794443358dfd
FIRMWARE_ARMBIAN_SITE = https://github.com/armbian/firmware
FIRMWARE_ARMBIAN_SITE_METHOD = git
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
