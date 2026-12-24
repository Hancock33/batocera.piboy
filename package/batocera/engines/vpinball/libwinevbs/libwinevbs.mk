################################################################################
#
# libwinevbs
#
################################################################################
# Version: Commits on Nov 28, 2026
LIBWINEVBS_VERSION = 47d6341ecb9e6e78ee0a8bdfa22b253a111a4345
LIBWINEVBS_SITE = $(call github,vpinball,libwinevbs,$(LIBWINEVBS_VERSION))
LIBWINEVBS_LICENSE = LGPL-2.1 (Wine), GPL-2.0 (ReactOS)
LIBWINEVBS_LICENSE_FILES = README.md
LIBWINEVBS_DEPENDENCIES = host-bison

LIBWINEVBS_SUPPORTS_IN_SOURCE_BUILD = NO
LIBWINEVBS_INSTALL_STAGING = YES

LIBWINEVBS_CONF_OPTS += $(VPINBALL_COMMON_CONF_OPTS)

$(eval $(cmake-package))
