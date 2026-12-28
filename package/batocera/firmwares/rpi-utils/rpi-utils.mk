################################################################################
#
# rpi-utils
#
################################################################################
# Version: Commits on Dec 22, 2026
RPI_UTILS_VERSION = c766eb31efe79da8ad9043ca058351f3811f0382
RPI_UTILS_SITE = $(call github,raspberrypi,utils,$(RPI_UTILS_VERSION))
RPI_UTILS_LICENSE = BSD-3-Clause
RPI_UTILS_LICENSE_FILES = LICENCE
RPI_UTILS_DEPENDENCIES = dtc ncurses

RPI_UTILS_INSTALL_STAGING = YES

RPI_UTILS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
RPI_UTILS_CONF_OPTS += -DCMAKE_EXE_LINKER_FLAGS="-Wl,-O1,--as-needed -fuse-ld=mold -ltinfo"

# Only builds rpifwcrypto if the GnuTLS headers are installed
ifeq ($(BR2_PACKAGE_GNUTLS),y)
RPI_UTILS_DEPENDENCIES += gnutls
endif

$(eval $(cmake-package))
