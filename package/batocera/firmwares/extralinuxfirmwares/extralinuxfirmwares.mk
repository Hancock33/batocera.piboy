################################################################################
#
# extralinuxfirmwares
#
################################################################################
# Version: Commits on May 10, 2024
EXTRALINUXFIRMWARES_VERSION = e9c1d95f2d707ddd7bb0ef9e4711914de3cb60c2
EXTRALINUXFIRMWARES_SITE = $(call github,batocera-linux,extralinuxfirmwares,$(EXTRALINUXFIRMWARES_VERSION))
EXTRALINUXFIRMWARES_LICENSE = PROPRIETARY
EXTRALINUXFIRMWARES_DEPENDENCIES = alllinuxfirmwares

EXTRALINUXFIRMWARES_TARGET_DIR = $(TARGET_DIR)/lib/firmware/

define EXTRALINUXFIRMWARES_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(EXTRALINUXFIRMWARES_TARGET_DIR)
	# firmware-orangepi leaves symlinks in uwe5622, which cp would try to write through
	rsync -a --exclude='/.*' --exclude=/README.md $(@D)/ $(EXTRALINUXFIRMWARES_TARGET_DIR)
endef

$(eval $(generic-package))
