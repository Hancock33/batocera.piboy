################################################################################
#
# hatari
#
################################################################################
# Version: Commits on Dec 16, 2026
HATARI_VERSION = 081df2008984fdca5638a8b56c96d37e81b4114a
HATARI_SITE = $(call github,hatari,hatari,$(HATARI_VERSION))
HATARI_LICENSE = GPL-3.0
HATARI_DEPENDENCIES = libcapsimage libpng sdl2 zlib
HATARI_EMULATOR_INFO = hatari.emulator.yml

HATARI_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

define HATARI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/hatari $(TARGET_DIR)/usr/bin/hatari
	$(INSTALL) -d $(TARGET_DIR)/usr/share/hatari
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
