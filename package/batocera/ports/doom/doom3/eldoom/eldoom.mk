################################################################################
#
# eldoom
#
################################################################################
# Version: Commits on Jun 07, 2026
ELDOOM_VERSION = e6461952e6d2dc882ad06d365ec78c7c0eebcce4
ELDOOM_BRANCH = eldoom
ELDOOM_SITE = $(call github,dhewm,dhewm3-sdk,$(ELDOOM_VERSION))
ELDOOM_LICENSE = GPL-3.0
ELDOOM_LICENSE_FILES = COPYING.txt
ELDOOM_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define ELDOOM_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
ELDOOM_POST_PATCH_HOOKS += ELDOOM_REMOVE_FINITE_MATH
endif

define ELDOOM_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/eldoom*.so
endef

$(eval $(cmake-package))
