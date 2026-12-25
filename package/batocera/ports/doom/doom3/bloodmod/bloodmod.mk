################################################################################
#
# bloodmod
#
################################################################################
# Version: Commits on Jun 07, 2026
BLOODMOD_VERSION = 67bc24c623232efd947f9005026f7ac6dabc62d9
BLOODMOD_BRANCH = bloodmod
BLOODMOD_SITE = $(call github,dhewm,dhewm3-sdk,$(BLOODMOD_VERSION))
BLOODMOD_LICENSE = GPL-3.0
BLOODMOD_LICENSE_FILES = COPYING.txt
BLOODMOD_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define BLOODMOD_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
BLOODMOD_POST_PATCH_HOOKS += BLOODMOD_REMOVE_FINITE_MATH
endif

define BLOODMOD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/bloodmod*.so
endef

$(eval $(cmake-package))
