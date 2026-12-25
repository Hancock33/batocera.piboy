################################################################################
#
# python-adafruit-blinka
#
################################################################################
# Version: Commits on Dec 21, 2026
PYTHON_ADAFRUIT_BLINKA_VERSION = 10.6.0
PYTHON_ADAFRUIT_BLINKA_SOURCE = adafruit_blinka-$(PYTHON_ADAFRUIT_BLINKA_VERSION).tar.gz
PYTHON_ADAFRUIT_BLINKA_SITE = https://files.pythonhosted.org/packages/57/38/be6baa6fa86d61fc6a5a1752baf781c9fd7255157be7cf1e206e5685ce2d
PYTHON_ADAFRUIT_BLINKA_LICENSE = MIT
PYTHON_ADAFRUIT_BLINKA_LICENSE_FILES = LICENSE
PYTHON_ADAFRUIT_BLINKA_DEPENDENCIES += python-adafruit-platformdetect python-numpy

PYTHON_ADAFRUIT_BLINKA_SETUP_TYPE = setuptools
PYTHON_ADAFRUIT_BLINKA_BIN_ARCH_EXCLUDE += usr/lib/python$(PYTHON3_VERSION_MAJOR)/site-packages/adafruit_blinka/microcontroller/bcm283x/pulseio
PYTHON_ADAFRUIT_BLINKA_BIN_ARCH_EXCLUDE += usr/lib/python$(PYTHON3_VERSION_MAJOR)/site-packages/adafruit_blinka/microcontroller/amlogic/a311d/pulseio

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
PYTHON_ADAFRUIT_BLINKA_DEPENDENCIES += python-binho-host-adapter
endif

# The Amlogic PulseIn helpers need libgpiod v1, which cannot be installed
# together with the libgpiod2 used here
define PYTHON_ADAFRUIT_BLINKA_REMOVE_PULSEIN
	rm -f $(TARGET_DIR)/usr/lib/python$(PYTHON3_VERSION_MAJOR)/site-packages/adafruit_blinka/microcontroller/amlogic/*/pulseio/libgpiod_pulsein*
endef
PYTHON_ADAFRUIT_BLINKA_POST_INSTALL_TARGET_HOOKS += PYTHON_ADAFRUIT_BLINKA_REMOVE_PULSEIN

$(eval $(python-package))
