################################################################################
#
# miniz
#
################################################################################
# Version: Commits on Jul 01, 2026
MINIZ_VERSION = 3.1.2
MINIZ_SITE = $(call github,richgel999,miniz,$(MINIZ_VERSION))
MINIZ_LICENSE = MIT
MINIZ_LICENSE_FILES = LICENSE

MINIZ_SUPPORTS_IN_SOURCE_BUILD = NO
MINIZ_INSTALL_STAGING = YES

MINIZ_CONF_OPTS += -DBUILD_EXAMPLES=OFF
MINIZ_CONF_OPTS += -DBUILD_SHARED_LIBS=ON

$(eval $(cmake-package))
$(eval $(host-cmake-package))
