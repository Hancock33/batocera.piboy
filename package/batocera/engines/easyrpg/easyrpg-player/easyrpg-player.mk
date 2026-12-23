################################################################################
#
# easyrpg-player
#
################################################################################
# Version: Commits on Dec 23, 2026
EASYRPG_PLAYER_VERSION = 49822362ff4fa3c9cae17d52625fdd8096e83498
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
