################################################################################
#
# pysdl2
#
################################################################################
# Version: Commits on May 27, 2026
PYSDL2_VERSION = 4aebd3aa6f8d2500c862524ea6253d7f601cd4bd
PYSDL2_SITE = $(call github,py-sdl,py-sdl2,$(PYSDL2_VERSION))
PYSDL2_LICENSE = CC0-1.0
PYSDL2_LICENSE_FILES = doc/copying.rst
PYSDL2_DEPENDENCIES = host-python-setuptools-scm

PYSDL2_SETUP_TYPE = setuptools

$(eval $(python-package))
