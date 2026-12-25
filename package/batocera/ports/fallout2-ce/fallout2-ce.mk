################################################################################
#
# fallout2-ce
#
################################################################################
# Version: Commits on Dec 25, 2026
FALLOUT2_CE_VERSION = 5e802fb4058647841d451ac959a9315d1cfa6579
FALLOUT2_CE_SITE = $(call github,fallout2-ce,fallout2-ce,$(FALLOUT2_CE_VERSION))
FALLOUT2_CE_LICENSE = Sustainable Use License
FALLOUT2_CE_LICENSE_FILES = LICENSE.md
FALLOUT2_CE_DEPENDENCIES = sdl2 zlib
FALLOUT2_CE_EMULATOR_INFO = fallout2-ce.emulator.yml

FALLOUT2_CE_CONF_OPTS += -DFALLOUT_VENDORED=OFF

define FALLOUT2_CE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/fallout2-ce $(TARGET_DIR)/usr/bin/fallout2-ce
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fallout2-ce
	cp -r $(@D)/files/ce.dat $(TARGET_DIR)/usr/share/fallout2-ce
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
