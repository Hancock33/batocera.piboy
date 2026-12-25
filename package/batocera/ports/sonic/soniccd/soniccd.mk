################################################################################
#
# soniccd
#
################################################################################
# Version: Commits on Dec 23, 2026
SONICCD_VERSION = c547a9862b9bea1f39acddd71627125a6f01ecbd
SONICCD_SITE = https://github.com/RSDKModding/RSDKv3-Decompilation.git
SONICCD_SITE_METHOD = git
SONICCD_GIT_SUBMODULES = YES
SONICCD_LICENSE = Custom
SONICCD_DEPENDENCIES = libogg libtheora libvorbis sdl2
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
