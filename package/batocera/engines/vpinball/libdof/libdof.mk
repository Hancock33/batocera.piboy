################################################################################
#
# libdof
#
################################################################################
# Version: Commits on Dec 20, 2026
LIBDOF_VERSION = 6a68c91cec3e2aee2e7df1fc6570541e37a7f6e4
LIBDOF_SITE = $(call github,jsm174,libdof,$(LIBDOF_VERSION))
LIBDOF_LICENSE = GPL-3.0+
LIBDOF_LICENSE_FILES = LICENSE
LIBDOF_DEPENDENCIES = cargs hidapi libftdi1 libserialport libusb sockpp

LIBDOF_SUPPORTS_IN_SOURCE_BUILD = NO
LIBDOF_INSTALL_STAGING = YES

LIBDOF_CONF_OPTS += $(VPINBALL_COMMON_CONF_OPTS)

$(eval $(cmake-package))
