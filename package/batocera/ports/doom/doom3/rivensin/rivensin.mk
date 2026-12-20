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

define RIVENSIN_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/dhewm3 $(@D)/rivensin*.so
endef

$(eval $(cmake-package))
