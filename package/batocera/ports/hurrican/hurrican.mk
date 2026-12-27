################################################################################
#
# hurrican
#
################################################################################
# Version: Commits on Dec 31, 2025
HURRICAN_VERSION = 0d91d1f2d40f38d21e7f41afc01369ee55649fb6
HURRICAN_SITE = $(call github,HurricanGame,Hurrican,$(HURRICAN_VERSION))
HURRICAN_LICENSE = GPL-2.0
HURRICAN_DEPENDENCIES = glm libepoxy sdl2 sdl2_image sdl2_mixer
HURRICAN_EMULATOR_INFO = hurrican.emulator.yml

HURRICAN_SUPPORTS_IN_SOURCE_BUILD = NO
HURRICAN_SUBDIR = Hurrican

HURRICAN_CONF_OPTS += -DRENDERER=GLES2
HURRICAN_CONF_OPTS += -DUSE_PRECOMPILED_HEADERS=OFF

# Fetch the submodule separately, there is no need to clone the git repo
# Update this commit to match the submodule on version bumps
HURRICAN_SDL2_CMAKE_SCRIPTS_VERSION = e037fb54f32973343fada6a051d3a3f8adf3a4a0
HURRICAN_SDL2_CMAKE_SCRIPTS_SOURCE = sdl2-cmake-scripts-$(HURRICAN_SDL2_CMAKE_SCRIPTS_VERSION).tar.gz
HURRICAN_EXTRA_DOWNLOADS = $(call github,tcbrindle,sdl2-cmake-scripts,$(HURRICAN_SDL2_CMAKE_SCRIPTS_VERSION))/$(HURRICAN_SDL2_CMAKE_SCRIPTS_SOURCE)

define HURRICAN_EXTRACT_SUBMODULES
	$(INSTALL) -d $(@D)/Hurrican/3rdparty/sdl2-cmake-scripts
	$(TAR) -xzf $(HURRICAN_DL_DIR)/$(HURRICAN_SDL2_CMAKE_SCRIPTS_SOURCE) -C $(@D)/Hurrican/3rdparty/sdl2-cmake-scripts --strip-components=1
endef
HURRICAN_POST_EXTRACT_HOOKS += HURRICAN_EXTRACT_SUBMODULES

define HURRICAN_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/hurrican/
	$(INSTALL) -D -m 0755 $(@D)/Hurrican/buildroot-build/hurrican $(TARGET_DIR)/usr/bin/hurrican
	cp -a $(@D)/Hurrican/data $(TARGET_DIR)/usr/share/hurrican/
	cp -a $(@D)/Hurrican/lang $(TARGET_DIR)/usr/share/hurrican/
	rm -rf $(TARGET_DIR)/usr/share/hurrican/data/textures/pvr
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/hurrican
	cp -a  $(HURRICAN_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/hurrican/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
