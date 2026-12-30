################################################################################
#
# devilutionx
#
################################################################################
# Version: Commits on Dec 30, 2026
DEVILUTIONX_VERSION = 2f3b12ee3c4108ca8c3a6f41730f1ebcf25b1071
DEVILUTIONX_SITE = $(call github,diasurgical,devilutionX,$(DEVILUTIONX_VERSION))
DEVILUTIONX_LICENSE = Sustainable Use License
DEVILUTIONX_LICENSE_FILES = LICENSE.md
DEVILUTIONX_DEPENDENCIES += bzip2 libpng libsodium lua sdl3 sdl3_image sdl3_mixer zlib
DEVILUTIONX_DEPENDENCIES += host-gettext
DEVILUTIONX_EMULATOR_INFO = devilutionx.emulator.yml

DEVILUTIONX_SUPPORTS_IN_SOURCE_BUILD = NO

# Prefill the player name when creating a new character, in case the device does
# not have a keyboard.
DEVILUTIONX_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
DEVILUTIONX_CONF_OPTS += -DBUILD_TESTING=OFF
DEVILUTIONX_CONF_OPTS += -DCPACK=ON
DEVILUTIONX_CONF_OPTS += -DDEVILUTIONX_SYSTEM_SDL3=ON
DEVILUTIONX_CONF_OPTS += -DPREFILL_PLAYER_NAME=ON
DEVILUTIONX_CONF_OPTS += -DUSE_LD_MOLD=ON
DEVILUTIONX_CONF_OPTS += -DUSE_SDL3=ON

define DEVILUTIONX_INSTALL_TARGET_ASSETS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/diablo
	mv $(TARGET_DIR)/usr/bin/devilutionx	$(TARGET_DIR)/usr/bin/diablo
	cp -a $(@D)/buildroot-build/assets		$(TARGET_DIR)/usr/bin/diablo
endef

DEVILUTIONX_POST_INSTALL_TARGET_HOOKS += DEVILUTIONX_INSTALL_TARGET_ASSETS

$(eval $(cmake-package))
$(eval $(emulator-info-package))
