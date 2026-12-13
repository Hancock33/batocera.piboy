################################################################################
#
# picade
#
################################################################################
# Version: Commits on Sept 08, 2025
PICADE_VERSION = f97c2ac7211c8d9ff866b22a82c3b2ae6d01e0df
PICADE_SITE = $(call github,pimoroni,picade-hat,$(PICADE_VERSION))
PICADE_DEPENDENCIES += host-dtc

PICADE_INSTALL_IMAGES = YES

define PICADE_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) $(TARGET_CONFIGURE_OPTS) -C $(@D)
endef

define PICADE_INSTALL_IMAGES_CMDS
	$(INSTALL) -D -m 0644 $(@D)/picade.dtbo $(BINARIES_DIR)/rpi-firmware/overlays/picade.dtbo
endef

$(eval $(generic-package))
