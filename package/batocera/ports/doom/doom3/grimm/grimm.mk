################################################################################
#
# grimm
#
################################################################################
# Version: Commits on Jun 07, 2026
GRIMM_VERSION = 34cb764c9e618c3073ed645ac71666559334bb17
GRIMM_BRANCH = grimm
GRIMM_SITE = $(call github,dhewm,dhewm3-sdk,$(GRIMM_VERSION))
GRIMM_LICENSE = GPL-3.0
GRIMM_LICENSE_FILES = COPYING.txt
GRIMM_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define GRIMM_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
GRIMM_POST_PATCH_HOOKS += GRIMM_REMOVE_FINITE_MATH
endif

define GRIMM_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/grimm*.so
endef

$(eval $(cmake-package))
