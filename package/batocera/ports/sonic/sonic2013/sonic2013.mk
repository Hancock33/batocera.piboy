################################################################################
#
# sonic2013
#
################################################################################
# Version: Commits on Dec 31, 2026
SONIC2013_VERSION = daa8f0bdf107a59e9edd0c9202f51c96ab35b054
SONIC2013_SITE = $(call github,RSDKModding,RSDKv4-Decompilation,$(SONIC2013_VERSION))
SONIC2013_LICENSE = Custom
SONIC2013_DEPENDENCIES = asio libogg libvorbis sdl2 stb tinyxml2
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
