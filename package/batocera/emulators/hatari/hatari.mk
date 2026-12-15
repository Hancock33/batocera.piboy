################################################################################
#
# hatari
#
################################################################################
# Version: Commits on Dec 14, 2026
HATARI_VERSION = bc1f67ac4fac567a450318dadef2196fab322fd0
HATARI_SITE = $(call github,hatari,hatari,$(HATARI_VERSION))
HATARI_LICENSE = GPL-3.0
HATARI_DEPENDENCIES = libcapsimage libpng sdl2 zlib
HATARI_EMULATOR_INFO = hatari.emulator.yml

HATARI_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

define HATARI_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -D $(@D)/src/hatari $(TARGET_DIR)/usr/bin/hatari
	mkdir -p $(TARGET_DIR)/usr/share/hatari
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
