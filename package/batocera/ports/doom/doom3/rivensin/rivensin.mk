################################################################################
#
# rivensin
#
################################################################################
# Version: Commits on Jun 07, 2026
RIVENSIN_VERSION = a4dfc7ca5f338df50eac83806e123f88121d58a5
RIVENSIN_BRANCH = rivensin
RIVENSIN_SITE = $(call github,dhewm,dhewm3-sdk,$(RIVENSIN_VERSION))
RIVENSIN_LICENSE = GPL-3.0
RIVENSIN_LICENSE_FILES = COPYING.txt
RIVENSIN_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define RIVENSIN_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
RIVENSIN_POST_PATCH_HOOKS += RIVENSIN_REMOVE_FINITE_MATH
endif

define RIVENSIN_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/rivensin*.so
endef

$(eval $(cmake-package))
