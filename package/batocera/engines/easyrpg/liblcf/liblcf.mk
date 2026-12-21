################################################################################
#
# liblcf
#
################################################################################
# Version: Commits on Dec 21, 2026
LIBLCF_VERSION = c63e590a602bef251c3f186541ff8c0254b54af1
LIBLCF_SITE = $(call github,EasyRPG,liblcf,$(LIBLCF_VERSION))
LIBLCF_LICENSE = MIT
LIBLCF_DEPENDENCIES = expat icu inih

LIBLCF_SUPPORTS_IN_SOURCE_BUILD = NO

# We need staging install for player cmake build
LIBLCF_INSTALL_STAGING = YES

$(eval $(cmake-package))
