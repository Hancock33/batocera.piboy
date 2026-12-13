################################################################################
#
# libxmp
#
################################################################################
# Version: Commits on Oct 10, 2026
LIBXMP_VERSION = libxmp-4.7.4
LIBXMP_SITE = $(call github,libxmp,libxmp,$(LIBXMP_VERSION))
LIBXMP_LICENSE = MIT
LIBXMP_LICENSE_FILES = docs/COPYING
LIBXMP_DEPENDENCIES = host-pkgconf

LIBXMP_INSTALL_STAGING = YES
LIBXMP_AUTORECONF = YES

$(eval $(autotools-package))
