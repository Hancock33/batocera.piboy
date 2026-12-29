################################################################################
#
# fallout2-ce
#
################################################################################
# Version: Commits on Dec 29, 2026
FALLOUT2_CE_VERSION = 12eeb4f5148a0c0c5df0244f48b84df12f5eba42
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

define FALLOUT2_CE_INSTALL_EVMAPY
	# evmap config
	$(INSTALL) -D -m 0644 $(FALLOUT2_CE_PKGDIR)/fallout2-ce.keys $(TARGET_DIR)/usr/share/evmapy/fallout2-ce.keys
endef

FALLOUT2_CE_POST_INSTALL_TARGET_HOOKS += FALLOUT2_CE_INSTALL_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
