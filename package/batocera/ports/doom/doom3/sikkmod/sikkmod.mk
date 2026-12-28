################################################################################
#
# sikkmod
#
################################################################################
# Version: Commits on Jun 07, 2026
SIKKMOD_VERSION = 8dd804c33eed764ef96887dd7f1f42f64eebd7f8
SIKKMOD_BRANCH = sikkmod
SIKKMOD_SITE = $(call github,dhewm,dhewm3-sdk,$(SIKKMOD_VERSION))
SIKKMOD_LICENSE = GPL-3.0
SIKKMOD_LICENSE_FILES = COPYING.txt
SIKKMOD_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define SIKKMOD_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
SIKKMOD_POST_PATCH_HOOKS += SIKKMOD_REMOVE_FINITE_MATH
endif

define SIKKMOD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/sikkmod*.so
endef

$(eval $(cmake-package))
