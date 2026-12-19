################################################################################
#
# chromebook-linux-audio
#
################################################################################
# Version: Commits on Oct 05, 2026
CHROMEBOOK_LINUX_AUDIO_VERSION = 84b700e271145df82ae71d0497af11705a2bb166
CHROMEBOOK_LINUX_AUDIO_SITE = $(call github,WeirdTreeThing,chromebook-linux-audio,$(CHROMEBOOK_LINUX_AUDIO_VERSION))
CHROMEBOOK_LINUX_AUDIO_LICENSE = BSD-3-Clause
CHROMEBOOK_LINUX_AUDIO_LICENSE_FILES = LICENSE

# we need the alsa-ucm dependencies first
CHROMEBOOK_LINUX_AUDIO_DEPENDENCIES += alllinuxfirmwares alsa-ucm-conf alsa-utils chromebook-ucm-conf
CHROMEBOOK_LINUX_AUDIO_DEPENDENCIES += sound-open-firmware

define CHROMEBOOK_LINUX_AUDIO_INSTALL_TARGET_CMDS
	# AMD firmware
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/amd/sof/community $(TARGET_DIR)/lib/firmware/amd/sof-tplg
	rsync -a $(@D)/blobs/mdn/fw $(TARGET_DIR)/lib/firmware/amd/sof/community
	rsync -a $(@D)/blobs/mdn/tplg $(TARGET_DIR)/lib/firmware/amd/sof-tplg
	# Wireplumber configs
	$(INSTALL) -D -m 0644 $(@D)/conf/common/51-increase-headroom.conf $(TARGET_DIR)/etc/wireplumber/wireplumber.conf.d/51-increase-headroom.conf
endef

$(eval $(generic-package))
