################################################################################
#
# hatari
#
################################################################################
# Version: Commits on Dec 22, 2026
HATARI_VERSION = 92e8e1aaf067cc69a2c68854e1594d812df11a7f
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
