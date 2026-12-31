################################################################################
#
# python-adafruit-platformdetect
#
################################################################################
# Version: Commits on Dec 30, 2026
PYTHON_ADAFRUIT_PLATFORMDETECT_VERSION = 3.92.0
PYTHON_ADAFRUIT_PLATFORMDETECT_SOURCE = adafruit_platformdetect-$(PYTHON_ADAFRUIT_PLATFORMDETECT_VERSION).tar.gz
PYTHON_ADAFRUIT_PLATFORMDETECT_SITE = https://files.pythonhosted.org/packages/67/82/ea37ef7f3982690f987ed186fc9c4151cef0478885c3d9ad6f2df86a224f
PYTHON_ADAFRUIT_PLATFORMDETECT_LICENSE = MIT
PYTHON_ADAFRUIT_PLATFORMDETECT_LICENSE_FILES = LICENSE
PYTHON_ADAFRUIT_PLATFORMDETECT_DEPENDENCIES = host-python-setuptools-scm

PYTHON_ADAFRUIT_PLATFORMDETECT_SETUP_TYPE = setuptools

$(eval $(python-package))
