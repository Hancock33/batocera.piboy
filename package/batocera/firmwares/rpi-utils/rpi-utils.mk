################################################################################
#
# rpi-utils
#
################################################################################
# Version: Commits on Dec 11, 2026
RPI_UTILS_VERSION = f35f8bb97d39ed91d1f8adf5a2d5ab1ed50ecd3c
RPI_UTILS_SITE = $(call github,raspberrypi,utils,$(RPI_UTILS_VERSION))
RPI_UTILS_LICENSE = BSD-3-Clause
RPI_UTILS_LICENSE_FILES = LICENCE
RPI_UTILS_DEPENDENCIES = dtc

RPI_UTILS_INSTALL_STAGING = YES

RPI_UTILS_CONF_OPTS += -DCMAKE_EXE_LINKER_FLAGS="-Wl,-O1,--as-needed -fuse-ld=mold -ltinfo"
RPI_UTILS_CONF_OPTS += -DSTATIC=STATIC
RPI_UTILS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

$(eval $(cmake-package))
