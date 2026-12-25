################################################################################
#
# d3le
#
################################################################################
# Version: Commits on Jun 07, 2026
D3LE_VERSION = b6a499a246496429091b91495792d488ea6e2b60
D3LE_BRANCH = d3le
D3LE_SITE = $(call github,dhewm,dhewm3-sdk,$(D3LE_VERSION))
D3LE_LICENSE = GPL-3.0
D3LE_LICENSE_FILES = COPYING.txt
D3LE_DEPENDENCIES = dhewm3

D3LE_CONF_OPTS += -DBASE=OFF
D3LE_CONF_OPTS += -DD3XP=ON
D3LE_CONF_OPTS += -DD3XP_NAME=d3le

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define D3LE_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
D3LE_POST_PATCH_HOOKS += D3LE_REMOVE_FINITE_MATH
endif

define D3LE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/d3le.so
endef

$(eval $(cmake-package))
