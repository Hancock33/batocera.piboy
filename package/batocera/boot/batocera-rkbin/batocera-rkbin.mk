################################################################################
#
# batocera-rkbin
#
################################################################################
# Version: Commits on Nov 18, 2026
BATOCERA_RKBIN_VERSION = 290e719c708f17f36b5a13a4c620e7cda0f1ac46
BATOCERA_RKBIN_SITE = $(call github,batocera-linux,batocera-rkbin,$(BATOCERA_RKBIN_VERSION))
BATOCERA_RKBIN_LICENSE = PROPRIETARY
BATOCERA_RKBIN_LICENSE_FILES = LICENSE

BATOCERA_RKBIN_DIR = $(HOST_DIR)/share/batocera-rkbin

define HOST_BATOCERA_RKBIN_INSTALL_CMDS
	$(INSTALL) -d $(BATOCERA_RKBIN_DIR)
	cp -a $(@D)/bin $(@D)/tools $(BATOCERA_RKBIN_DIR)/
endef

$(eval $(host-generic-package))
