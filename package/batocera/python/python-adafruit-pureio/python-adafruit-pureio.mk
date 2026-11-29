################################################################################
#
# python-adafruit-pureio
#
################################################################################
# Version: Commits on Nov 23, 2026
PYTHON_ADAFRUIT_PUREIO_VERSION = 1.1.13
PYTHON_ADAFRUIT_PUREIO_SOURCE = adafruit_pureio-$(PYTHON_ADAFRUIT_PUREIO_VERSION).tar.gz
PYTHON_ADAFRUIT_PUREIO_SITE = https://files.pythonhosted.org/packages/d5/b5/d3cc91096a0a292e25f440b44cd8cf3810318591166290e70222729cd2d6
PYTHON_ADAFRUIT_PUREIO_SETUP_TYPE = setuptools
PYTHON_ADAFRUIT_PUREIO_LICENSE = MIT
PYTHON_ADAFRUIT_PUREIO_LICENSE_FILES = LICENSE

PYTHON_ADAFRUIT_PUREIO_DEPENDENCIES = host-python-setuptools-scm

$(eval $(python-package))
