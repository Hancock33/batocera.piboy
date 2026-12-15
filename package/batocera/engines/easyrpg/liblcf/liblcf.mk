################################################################################
#
# liblcf
#
################################################################################
# Version: Commits on Dec 15, 2026
LIBLCF_VERSION = 98460e4ff509fd0cc29cc2e60d6c6fd92cbb4c77
LIBLCF_SITE = $(call github,EasyRPG,liblcf,$(LIBLCF_VERSION))
LIBLCF_LICENSE = MIT
LIBLCF_DEPENDENCIES = expat icu inih

LIBLCF_SUPPORTS_IN_SOURCE_BUILD = NO

# We need staging install for player cmake build
LIBLCF_INSTALL_STAGING = YES

$(eval $(cmake-package))
