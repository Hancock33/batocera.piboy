################################################################################
#
# hatari
#
################################################################################
# Version: Commits on Nov 24, 2026
HATARI_VERSION = 36a8acf02bb3f08749d1a4db165f85328e60793b
HATARI_SITE = $(call github,hatari,hatari,$(HATARI_VERSION))
HATARI_LICENSE = GPL-3.0
HATARI_DEPENDENCIES = sdl2 zlib libpng libcapsimage
HATARI_EMULATOR_INFO = hatari.emulator.yml

HATARI_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

define HATARI_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -D $(@D)/src/hatari $(TARGET_DIR)/usr/bin/hatari
	mkdir -p $(TARGET_DIR)/usr/share/hatari
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
