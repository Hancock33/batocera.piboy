################################################################################
#
# python-hidapi
#
################################################################################
# Version: Commits on Dec 07, 2026
PYTHON_HIDAPI_VERSION = 0.16.0
PYTHON_HIDAPI_SOURCE = hidapi-$(PYTHON_HIDAPI_VERSION).tar.gz
PYTHON_HIDAPI_SITE = https://files.pythonhosted.org/packages/c0/9a/ee9ba032dd4461652ed0e4b58db9da04a6747f79a5841a0c0fc5ae1def67
PYTHON_HIDAPI_LICENSE = GPL-3.0
PYTHON_HIDAPI_LICENSE_FILES = LICENSE-gpl3.txt
PYTHON_HIDAPI_DEPENDENCIES = hidapi libusb udev
PYTHON_HIDAPI_DEPENDENCIES += host-python-cython

PYTHON_HIDAPI_SETUP_TYPE = setuptools

define PYTHON_HIDAPI_UPDATE_INCLUDE_PATH
	$(SED) "s+/usr/include/+$(STAGING_DIR)/usr/include/+g" $(@D)/setup.py
endef
PYTHON_HIDAPI_PRE_CONFIGURE_HOOKS += PYTHON_HIDAPI_UPDATE_INCLUDE_PATH

$(eval $(python-package))
