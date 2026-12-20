################################################################################
#
# easyrpg-player
#
################################################################################
# Version: Commits on Dec 15, 2026
EASYRPG_PLAYER_VERSION = 79bf7b00b9a7dc1d349f220b017f868f6f718375
EASYRPG_PLAYER_SITE = $(call github,EasyRPG,Player,$(EASYRPG_PLAYER_VERSION))
EASYRPG_PLAYER_LICENSE = MIT
EASYRPG_PLAYER_DEPENDENCIES += fluidsynth fmt freetype liblcf libpng libvorbis libxmp
EASYRPG_PLAYER_DEPENDENCIES += mpg123 opusfile pixman sdl2 speexdsp wildmidi zlib
EASYRPG_PLAYER_EMULATOR_INFO = easyrpg.emulator.yml

EASYRPG_PLAYER_SUPPORTS_IN_SOURCE_BUILD = NO

EASYRPG_PLAYER_CONF_OPTS += -DPLAYER_BUILD_EXECUTABLE=ON

define EASYRPG_PLAYER_EVMAPY
	$(INSTALL) -D -m 0644 $(EASYRPG_PLAYER_PKGDIR)/easyrpg.easyrpg.keys $(TARGET_DIR)/usr/share/evmapy/easyrpg.easyrpg.keys
endef

EASYRPG_PLAYER_POST_INSTALL_TARGET_HOOKS += EASYRPG_PLAYER_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
