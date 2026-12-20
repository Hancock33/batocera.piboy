################################################################################
#
# rpi-utils
#
################################################################################
# Version: Commits on Dec 15, 2026
RPI_UTILS_VERSION = 0042bc493d71c86f15c502c3cf34a1e2bab62842
RPI_UTILS_SITE = $(call github,raspberrypi,utils,$(RPI_UTILS_VERSION))
RPI_UTILS_LICENSE = BSD-3-Clause
RPI_UTILS_LICENSE_FILES = LICENCE
RPI_UTILS_DEPENDENCIES = dtc

RPI_UTILS_INSTALL_STAGING = YES

RPI_UTILS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
RPI_UTILS_CONF_OPTS += -DCMAKE_EXE_LINKER_FLAGS="-Wl,-O1,--as-needed -fuse-ld=mold -ltinfo"
RPI_UTILS_CONF_OPTS += -DSTATIC=STATIC

$(eval $(cmake-package))
