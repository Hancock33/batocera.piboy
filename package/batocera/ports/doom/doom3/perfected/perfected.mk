################################################################################
#
# perfected
#
################################################################################
# Version: Commits on Jun 07, 2026
PERFECTED_VERSION = 0976ee154cf62d9fb01a5b8456020acf32ff92ac
PERFECTED_BRANCH = perfected
PERFECTED_SITE = $(call github,dhewm,dhewm3-sdk,$(PERFECTED_VERSION))
PERFECTED_LICENSE = GPL-3.0
PERFECTED_LICENSE_FILES = COPYING.txt
PERFECTED_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define PERFECTED_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
PERFECTED_POST_PATCH_HOOKS += PERFECTED_REMOVE_FINITE_MATH
endif

define PERFECTED_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/perfected*.so
endef

$(eval $(cmake-package))
