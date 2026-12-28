################################################################################
#
# re2c
#
################################################################################
# Version: Commits on Aug 29, 2026
RE2C_VERSION = 4.6
RE2C_SITE = $(call github,skvadrik,re2c,$(RE2C_VERSION))
RE2C_LICENSE = Public Domain
RE2C_LICENSE_FILES = LICENSE

RE2C_CONF_OPTS += -DRE2C_BUILD_LIBS=OFF
RE2C_CONF_OPTS += -DRE2C_BUILD_TESTS=OFF
HOST_RE2C_CONF_OPTS += -DRE2C_BUILD_LIBS=OFF
HOST_RE2C_CONF_OPTS += -DRE2C_BUILD_TESTS=OFF

$(eval $(cmake-package))
$(eval $(host-cmake-package))
