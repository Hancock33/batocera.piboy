################################################################################
#
# sound-open-firmware
#
################################################################################
# Version: Commits on Oct 07, 2026
SOUND_OPEN_FIRMWARE_VERSION = v2026.09.2
SOUND_OPEN_FIRMWARE_SOURCE = sof-bin-$(patsubst v%,%,$(SOUND_OPEN_FIRMWARE_VERSION)).tar.gz
SOUND_OPEN_FIRMWARE_SITE = https://github.com/thesofproject/sof-bin/releases/download/$(SOUND_OPEN_FIRMWARE_VERSION)
SOUND_OPEN_FIRMWARE_LICENSE = BSD-3-Clause, PROPRIETARY
SOUND_OPEN_FIRMWARE_LICENSE_FILES = LICENCE.Intel LICENCE.NXP Notice.NXP
SOUND_OPEN_FIRMWARE_DEPENDENCIES = alllinuxfirmwares alsa-lib alsa-utils

define SOUND_OPEN_FIRMWARE_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/intel
	rsync -a --force $(@D)/sof* $(TARGET_DIR)/lib/firmware/intel/
endef

$(eval $(generic-package))
