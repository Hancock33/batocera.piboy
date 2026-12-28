################################################################################
#
# hardcorps
#
################################################################################
# Version: Commits on Jun 07, 2026
HARDCORPS_VERSION = b767e8cf42428e9aa32817cc4456f5bfe8ed8262
HARDCORPS_BRANCH = hardcorps
HARDCORPS_SITE = $(call github,dhewm,dhewm3-sdk,$(HARDCORPS_VERSION))
HARDCORPS_LICENSE = GPL-3.0
HARDCORPS_LICENSE_FILES = COPYING.txt
HARDCORPS_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define HARDCORPS_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
HARDCORPS_POST_PATCH_HOOKS += HARDCORPS_REMOVE_FINITE_MATH
endif

define HARDCORPS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/hardcorps*.so
endef

$(eval $(cmake-package))
