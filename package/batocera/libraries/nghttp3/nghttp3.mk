################################################################################
#
# nghttp3
#
################################################################################
# Version: Commits on Dec 20, 2026
NGHTTP3_VERSION = v1.20.0
NGHTTP3_SITE = https://github.com/ngtcp2/nghttp3.git
NGHTTP3_SITE_METHOD = git
NGHTTP3_GIT_SUBMODULES = YES
NGHTTP3_LICENSE = MIT
NGHTTP3_LICENSE_FILES = COPYING

NGHTTP3_SUPPORTS_IN_SOURCE_BUILD = NO
NGHTTP3_INSTALL_STAGING = YES
NGHTTP3_INSTALL_TARGET = NO

NGHTTP3_CONF_OPTS += -DENABLE_LIB_ONLY=ON

$(eval $(cmake-package))
