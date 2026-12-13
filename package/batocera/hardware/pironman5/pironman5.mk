################################################################################
#
# pironman5
#
################################################################################
# Version: Commits on Nov 14, 2026
PIRONMAN5_VERSION = v1.3.22-test4
PIRONMAN5_SITE = $(call github,sunfounder,pironman5,$(PIRONMAN5_VERSION))
PIRONMAN5_SETUP_TYPE = setuptools
PIRONMAN5_LICENSE = GPL-2.0
PIRONMAN5_LICENSE_FILES = LICENSE
PIRONMAN5_INSTALL_IMAGES = YES

PIRONMAN5_DEPENDENCIES += freetype i2c-tools kmod pm_auto python-gpiozero
PIRONMAN5_DEPENDENCIES += python-influxdb python-numpy rpi-eeprom sf_rpi_status

define PIRONMAN5_INSTALL_OVERLAY
	$(INSTALL) -D -m 0755 $(@D)/bin/pironman5 $(TARGET_DIR)/usr/bin/pironman5
	# copy our default config.json
	$(INSTALL) -D -m 0644 $(PIRONMAN5_PKGDIR)/config.json $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/pironman5/config.json
	# create a symbolic link to userdata to avoid multiple config.json files
	ln -sf /userdata/system/configs/pironman5/config.json $(TARGET_DIR)/usr/lib/python$(PYTHON3_VERSION_MAJOR)/site-packages/pironman5/config.json
endef

PIRONMAN5_POST_INSTALL_TARGET_HOOKS = PIRONMAN5_INSTALL_OVERLAY

define PIRONMAN5_INSTALL_DTBO
	$(INSTALL) -D -m 0644 -t $(BINARIES_DIR)/pironman5 $(@D)/sunfounder-pironman5*.dtbo
endef

PIRONMAN5_POST_INSTALL_IMAGES_HOOKS = PIRONMAN5_INSTALL_DTBO

$(eval $(python-package))
