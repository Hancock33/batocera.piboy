################################################################################
#
# realgibs
#
################################################################################
# Version: Commits on Jun 07, 2026
REALGIBS_VERSION = 83e0a5b96cba2fa36a22b8930245e482d4c36902
REALGIBS_BRANCH = realgibs
REALGIBS_SITE = $(call github,dhewm,dhewm3-sdk,$(REALGIBS_VERSION))
REALGIBS_LICENSE = GPL-3.0
REALGIBS_LICENSE_FILES = COPYING.txt
REALGIBS_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define REALGIBS_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
REALGIBS_POST_PATCH_HOOKS += REALGIBS_REMOVE_FINITE_MATH
endif

define REALGIBS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/realgibs*.so
endef

$(eval $(cmake-package))
