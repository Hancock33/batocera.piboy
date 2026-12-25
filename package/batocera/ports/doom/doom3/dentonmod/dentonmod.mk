################################################################################
#
# dentonmod
#
################################################################################
# Version: Commits on Jun 07, 2026
DENTONMOD_VERSION = 9342a53e63e2b281735241f4bff67bcd7612a7b5
DENTONMOD_BRANCH = dentonmod
DENTONMOD_SITE = $(call github,dhewm,dhewm3-sdk,$(DENTONMOD_VERSION))
DENTONMOD_LICENSE = GPL-3.0
DENTONMOD_LICENSE_FILES = COPYING.txt
DENTONMOD_DEPENDENCIES = dhewm3

DENTONMOD_CONF_OPTS += -DBASE_NAME=dentonmod

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define DENTONMOD_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
DENTONMOD_POST_PATCH_HOOKS += DENTONMOD_REMOVE_FINITE_MATH
endif

define DENTONMOD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/dentonmod*.so
endef

$(eval $(cmake-package))
