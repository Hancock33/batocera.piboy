################################################################################
#
# batocera-rkbin
#
################################################################################
# Version: Commits on Dec 29, 2026
BATOCERA_RKBIN_VERSION = 7329785bb646dfbeffbf4f4964182aedda5de523
BATOCERA_RKBIN_SITE = $(call github,batocera-linux,batocera-rkbin,$(BATOCERA_RKBIN_VERSION))
BATOCERA_RKBIN_LICENSE = PROPRIETARY
BATOCERA_RKBIN_LICENSE_FILES = LICENSE

BATOCERA_RKBIN_DIR = $(HOST_DIR)/share/batocera-rkbin

define HOST_BATOCERA_RKBIN_INSTALL_CMDS
	$(INSTALL) -d $(BATOCERA_RKBIN_DIR)
	cp -a $(@D)/bin $(@D)/tools $(BATOCERA_RKBIN_DIR)/
endef

$(eval $(host-generic-package))
