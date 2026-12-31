################################################################################
#
# soniccd
#
################################################################################
# Version: Commits on Dec 31, 2026
SONICCD_VERSION = 6be9c0a2f8c753e9a1256e9dbe1867f4d274eb04
SONICCD_SITE = $(call github,RSDKModding,RSDKv3-Decompilation,$(SONICCD_VERSION))
SONICCD_LICENSE = Custom
SONICCD_DEPENDENCIES = libogg libtheora libvorbis sdl2 tinyxml2
SONICCD_EMULATOR_INFO = soniccd.emulator.yml

SONICCD_SUPPORTS_IN_SOURCE_BUILD = NO

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
SONICCD_DEPENDENCIES += libgl libglew libglu
endif

define SONICCD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/RSDKv3 $(TARGET_DIR)/usr/bin/soniccd
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
