################################################################################
#
# libpinmame
#
################################################################################
# Version: Commits on Dec 25, 2026
LIBPINMAME_VERSION = 240a66fb1c355f418e22a91263def0e19c16d2ca
LIBPINMAME_SITE = $(call github,vpinball,pinmame,$(LIBPINMAME_VERSION))
LIBPINMAME_LICENSE = BSD-3-Clause
LIBPINMAME_LICENSE_FILES = LICENSE

LIBPINMAME_SUPPORTS_IN_SOURCE_BUILD = NO
LIBPINMAME_INSTALL_STAGING = YES

LIBPINMAME_CONF_OPTS += $(VPINBALL_COMMON_CONF_OPTS)

define LIBPINMAME_SETUP_CMAKE
	cp $(@D)/cmake/libpinmame/CMakeLists.txt $(@D)/CMakeLists.txt
endef
LIBPINMAME_PRE_CONFIGURE_HOOKS += LIBPINMAME_SETUP_CMAKE

$(eval $(cmake-package))
