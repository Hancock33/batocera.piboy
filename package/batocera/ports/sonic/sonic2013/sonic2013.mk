################################################################################
#
# sonic2013
#
################################################################################
# Version: Commits on Dec 23, 2026
SONIC2013_VERSION = 31eb802fc9ae9d23700e240a7ab6963be2f0c737
SONIC2013_SITE = https://github.com/RSDKModding/RSDKv4-Decompilation.git
SONIC2013_SITE_METHOD = git
SONIC2013_GIT_SUBMODULES = YES
SONIC2013_LICENSE = Custom
SONIC2013_DEPENDENCIES = libogg libvorbis sdl2
SONIC2013_EMULATOR_INFO = sonic2013.emulator.yml

SONIC2013_SUPPORTS_IN_SOURCE_BUILD = NO

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
SONIC2013_DEPENDENCIES += libgl libglew libglu
endif

define SONIC2013_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/RSDKv4 $(TARGET_DIR)/usr/bin/sonic2013
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
