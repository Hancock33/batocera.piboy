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

LIBXMP_INSTALL_STAGING = YES

LIBXMP_CONF_OPTS += -DBUILD_LITE=OFF
LIBXMP_CONF_OPTS += -DBUILD_SHARED=$(if $(BR2_STATIC_LIBS),OFF,ON)
LIBXMP_CONF_OPTS += -DBUILD_STATIC=$(if $(BR2_SHARED_LIBS),OFF,ON)
LIBXMP_CONF_OPTS += -DLIBXMP_DOCS=OFF
LIBXMP_CONF_OPTS += -DWITH_UNIT_TESTS=OFF

ifeq ($(BR2_TARGET_COMPILER_CLANG),y)
LIBXMP_CONF_OPTS += -DHAVE_ATTRIBUTE_SYMVER=OFF
endif

$(eval $(cmake-package))
