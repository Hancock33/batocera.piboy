################################################################################
#
# cdoom
#
################################################################################
# Version: Commits on Jun 07, 2026
CDOOM_VERSION = 60f24e4fe4bf758fe92010654f633572fcbcec9d
CDOOM_BRANCH = cdoom
CDOOM_SITE = $(call github,dhewm,dhewm3-sdk,$(CDOOM_VERSION))
CDOOM_LICENSE = GPL-3.0
CDOOM_LICENSE_FILES = COPYING.txt
CDOOM_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define CDOOM_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
CDOOM_POST_PATCH_HOOKS += CDOOM_REMOVE_FINITE_MATH
endif

define CDOOM_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/cdoom*.so
endef

$(eval $(cmake-package))
