################################################################################
#
# fitz
#
################################################################################
# Version: Commits on Jun 07, 2026
FITZ_VERSION = 81ca7a947a3a4996094be25a3be2f3a25a62c34b
FITZ_BRANCH = fitz
FITZ_SITE = $(call github,dhewm,dhewm3-sdk,$(FITZ_VERSION))
FITZ_LICENSE = GPL-3.0
FITZ_LICENSE_FILES = COPYING.txt
FITZ_DEPENDENCIES = dhewm3

# -ffinite-math-only causes errors on the Pi 5, so dhewm3 leaves it out too
ifeq ($(BR2_aarch64),y)
define FITZ_REMOVE_FINITE_MATH
	$(SED) 's/ -ffinite-math-only//' $(@D)/CMakeLists.txt
endef
FITZ_POST_PATCH_HOOKS += FITZ_REMOVE_FINITE_MATH
endif

define FITZ_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/fitz*.so
endef

$(eval $(cmake-package))
