################################################################################
#
# pironman5
#
################################################################################
# Version: Commits on Nov 14, 2026
PIRONMAN5_VERSION = v1.3.22-test4
PIRONMAN5_SITE = $(call github,sunfounder,pironman5,$(PIRONMAN5_VERSION))
PIRONMAN5_LICENSE = GPL-2.0
PIRONMAN5_LICENSE_FILES = LICENSE
PIRONMAN5_DEPENDENCIES += freetype i2c-tools kmod pm_auto python-gpiozero
PIRONMAN5_DEPENDENCIES += python-argcomplete python-influxdb python-numpy rpi-eeprom sf_rpi_status

PIRONMAN5_SETUP_TYPE = setuptools
PIRONMAN5_INSTALL_IMAGES = YES

define PIRONMAN5_INSTALL_OVERLAY
	$(INSTALL) -D -m 0644 $(PIRONMAN5_PKGDIR)/config.json $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/pironman5/config.json
endef

PIRONMAN5_POST_INSTALL_TARGET_HOOKS = PIRONMAN5_INSTALL_OVERLAY

define PIRONMAN5_INSTALL_DTBO
	$(INSTALL) -D -m 0644 -t $(BINARIES_DIR)/pironman5 $(@D)/overlays/sunfounder-pironman5*.dtbo
endef

PIRONMAN5_POST_INSTALL_IMAGES_HOOKS = PIRONMAN5_INSTALL_DTBO

$(eval $(python-package))
