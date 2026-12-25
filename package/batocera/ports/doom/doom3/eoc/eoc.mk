################################################################################
#
# eoc
#
################################################################################
# Version: Commits on Jun 07, 2026
EOC_VERSION = d97448a28c6234e060dd75a158b4357fa5801b8a
EOC_BRANCH = eoc
EOC_SITE = $(call github,dhewm,dhewm3-sdk,$(EOC_VERSION))
EOC_LICENSE = GPL-3.0
EOC_LICENSE_FILES = COPYING.txt
EOC_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define EOC_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
EOC_POST_PATCH_HOOKS += EOC_REMOVE_FINITE_MATH
endif

define EOC_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/eoc*.so
endef

$(eval $(cmake-package))
