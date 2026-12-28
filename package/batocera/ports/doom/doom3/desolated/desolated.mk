################################################################################
#
# desolated
#
################################################################################
# Version: Commits on Jun 07, 2026
DESOLATED_VERSION = e5501815ca7181b52432c4620dcd48ed2fa62402
DESOLATED_BRANCH = desolated
DESOLATED_SITE = $(call github,dhewm,dhewm3-sdk,$(DESOLATED_VERSION))
DESOLATED_LICENSE = GPL-3.0
DESOLATED_LICENSE_FILES = COPYING.txt
DESOLATED_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define DESOLATED_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
DESOLATED_POST_PATCH_HOOKS += DESOLATED_REMOVE_FINITE_MATH
endif

define DESOLATED_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/desolated*.so
endef

$(eval $(cmake-package))
