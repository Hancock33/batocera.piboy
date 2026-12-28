################################################################################
#
# cgenius
#
################################################################################
# Version: Commits on Sept 30, 2026
CGENIUS_VERSION = 58a3c4fd0782fa2a087e38a039599b2ecf69ccc9
CGENIUS_SITE = https://github.com/gerstrong/Commander-Genius
CGENIUS_SITE_METHOD = git
CGENIUS_GIT_SUBMODULES = YES
CGENIUS_LICENSE = GPL-3.0+
CGENIUS_LICENSE_FILES = LICENSE
CGENIUS_DEPENDENCIES += libcurl python-configobj sdl2 sdl2_image sdl2_mixer sdl2_ttf zlib
CGENIUS_DEPENDENCIES += host-xxd
CGENIUS_EMULATOR_INFO = cgenius.emulator.yml

CGENIUS_SUPPORTS_IN_SOURCE_BUILD = NO

CGENIUS_CONF_OPTS += -DBUILD_COSMOS=1
CGENIUS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
CGENIUS_CONF_OPTS += -DFULL_GAMES_SHAREDIR=/userdata/roms/ports/cgenius
CGENIUS_CONF_OPTS += -DGAMES_SHAREDIR=/userdata/roms/ports/cgenius
CGENIUS_CONF_OPTS += -DUSE_SDL3=OFF

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
CGENIUS_CONF_OPTS += -DUSE_OPENGL=ON
CGENIUS_DEPENDENCIES += libgl
else
CGENIUS_CONF_OPTS += -DUSE_OPENGL=OFF
endif

define CGENIUS_INSTALL_TARGET_ASSETS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/datainit/roms/ports/cgenius
	cp -r $(TARGET_DIR)/userdata/roms/ports/cgenius/commandergenius/. $(TARGET_DIR)/usr/share/batocera/datainit/roms/ports/cgenius
	rm -rf $(TARGET_DIR)/userdata/roms/ports/cgenius/commandergenius
endef

CGENIUS_POST_INSTALL_TARGET_HOOKS += CGENIUS_INSTALL_TARGET_ASSETS

$(eval $(cmake-package))
$(eval $(emulator-info-package))
