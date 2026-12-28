################################################################################
#
# zycore-c
#
################################################################################
# Version: Commits on Feb 09, 2025
ZYCORE_C_VERSION = v1.5.2
ZYCORE_C_SITE = $(call github,zyantific,zycore-c,$(ZYCORE_C_VERSION))
ZYCORE_C_LICENSE = MIT
ZYCORE_C_LICENSE_FILES = LICENSE
ZYCORE_C_INSTALL_STAGING = YES
ZYCORE_C_INSTALL_TARGET = NO
ZYCORE_C_SUPPORTS_IN_SOURCE_BUILD = NO

ZYCORE_C_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON
ZYCORE_C_CONF_OPTS += -DCMAKE_POSITION_INDEPENDENT_CODE=ON
ZYCORE_C_CONF_OPTS += -DZYCORE_BUILD_SHARED_LIB=OFF

$(eval $(cmake-package))
