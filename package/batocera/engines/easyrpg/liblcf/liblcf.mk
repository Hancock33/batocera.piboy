################################################################################
#
# liblcf
#
################################################################################
# Version: Commits on Dec 22, 2026
LIBLCF_VERSION = 2df84eb9dc9ce239dc0627763f7e4c92e9a2aabb
LIBLCF_SITE = $(call github,EasyRPG,liblcf,$(LIBLCF_VERSION))
LIBLCF_LICENSE = MIT
LIBLCF_DEPENDENCIES = expat icu inih

LIBLCF_SUPPORTS_IN_SOURCE_BUILD = NO

# We need staging install for player cmake build
LIBLCF_INSTALL_STAGING = YES

$(eval $(cmake-package))
