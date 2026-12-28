################################################################################
#
# fallout1-ce
#
################################################################################
# Version: Commits on Jan 15, 2025
FALLOUT1_CE_VERSION = 0609bcfd0ec40ff0571d0f57fab2821eb461dc8b
FALLOUT1_CE_SITE = $(call github,alexbatalov,fallout1-ce,$(FALLOUT1_CE_VERSION))
FALLOUT1_CE_LICENSE = Sustainable Use License
FALLOUT1_CE_LICENSE_FILES = LICENSE.md
FALLOUT1_CE_DEPENDENCIES = sdl2
FALLOUT1_CE_EMULATOR_INFO = fallout1-ce.emulator.yml

FALLOUT1_CE_SUPPORTS_IN_SOURCE_BUILD = NO

define FALLOUT1_CE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/fallout-ce $(TARGET_DIR)/usr/bin/fallout1-ce
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib $(@D)/buildroot-build/_deps/adecode-build/libadecode-static.so $(@D)/buildroot-build/_deps/fpattern-build/libfpattern-static.so
endef

define FALLOUT1_CE_INSTALL_EVMAPY
	# evmap config
	$(INSTALL) -D -m 0644 $(FALLOUT1_CE_PKGDIR)/fallout1-ce.keys $(TARGET_DIR)/usr/share/evmapy/fallout1-ce.keys
endef

FALLOUT1_CE_POST_INSTALL_TARGET_HOOKS += FALLOUT1_CE_INSTALL_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
