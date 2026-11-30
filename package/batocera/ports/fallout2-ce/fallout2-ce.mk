################################################################################
#
# fallout2-ce
#
################################################################################
# Version: Commits on Nov 30, 2026
FALLOUT2_CE_VERSION = 0d66b046df4d38f136574de12a1f42ef860f6321
FALLOUT2_CE_SITE = $(call github,fallout2-ce,fallout2-ce,$(FALLOUT2_CE_VERSION))
FALLOUT2_CE_LICENSE = Sustainable Use License
FALLOUT2_CE_LICENSE_FILES = LICENSE.md
FALLOUT2_CE_DEPENDENCIES = sdl2
FALLOUT2_CE_EMULATOR_INFO = fallout2-ce.emulator.yml

FALLOUT2_CE_CONF_OPTS += -DFALLOUT_VENDORED=OFF

define FALLOUT2_CE_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -D $(@D)/fallout2-ce $(TARGET_DIR)/usr/bin/fallout2-ce
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
