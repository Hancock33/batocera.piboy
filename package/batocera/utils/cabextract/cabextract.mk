################################################################################
#
# cabextract
#
################################################################################
# Version: Commits on Nov 12, 2026
CABEXTRACT_VERSION = v1.12
CABEXTRACT_SITE = $(call github,kyz,libmspack,$(CABEXTRACT_VERSION))
CABEXTRACT_LICENSE = GPL-2.0+ (cabextract), LGPL-2.1 (libmspack)
CABEXTRACT_LICENSE_FILES = libmspack/COPYING.LIB
CABEXTRACT_DEPENDENCIES = libmspack
CABEXTRACT_DEPENDENCIES += host-pkgconf

CABEXTRACT_INSTALL_STAGING = YES
CABEXTRACT_SUBDIR = cabextract

# AM_ICONV comes from the gettext of the build machine
define CABEXTRACT_AUTOCONFIG
	cd $(@D)/cabextract && PATH=/usr/bin autoreconf -f -i
endef
CABEXTRACT_PRE_CONFIGURE_HOOKS += CABEXTRACT_AUTOCONFIG
HOST_CABEXTRACT_PRE_CONFIGURE_HOOKS += CABEXTRACT_AUTOCONFIG

CABEXTRACT_CONF_OPTS += --with-external-libmspack

$(eval $(autotools-package))
$(eval $(host-autotools-package))
