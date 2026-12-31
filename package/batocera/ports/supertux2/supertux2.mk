################################################################################
#
# supertux2
#
################################################################################
# Version: Commits on Dec 31, 2026
SUPERTUX2_VERSION = c22f87dd9fa3f70d8be8ee933a160a9a1acf645c
SUPERTUX2_SITE = https://github.com/SuperTux/supertux.git
SUPERTUX2_SITE_METHOD = git
SUPERTUX2_GIT_SUBMODULES = YES

SUPERTUX2_SUPPORTS_IN_SOURCE_BUILD = NO

# Supertux itself is GPL-3.0+, but it bundles a few libraries with different
# licences (sexp-cpp, squirrel, tinygettext) which are linked statically.
SUPERTUX2_LICENSE = GPL-3.0+ (code), CC-BY-SA-2.0, CC-BY-SA-3.0, CC-BY-SA-4.0, GPL-2.0+ (images music sounds)
SUPERTUX2_LICENSE_FILES = LICENSE.txt data/AUTHORS
SUPERTUX2_DEPENDENCIES = fmt freetype glm libcurl libogg libpng libvorbis openal
SUPERTUX2_DEPENDENCIES += physfs sdl3 sdl3_image sdl3_ttf zlib
SUPERTUX2_DEPENDENCIES += host-pkgconf
SUPERTUX2_EMULATOR_INFO = supertux2.emulator.yml

SUPERTUX2_CONF_OPTS += -DBUILD_DOCUMENTATION=OFF
SUPERTUX2_CONF_OPTS += -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF
SUPERTUX2_CONF_OPTS += -DINSTALL_SUBDIR_BIN="bin"
SUPERTUX2_CONF_OPTS += -DINSTALL_SUBDIR_SHARE="share/supertux2"
SUPERTUX2_CONF_OPTS += -DSUPERTUX_PCH=OFF

# OpenGL needs GLEW, without it only the SDL renderer is built
ifeq ($(BR2_PACKAGE_LIBGLEW),y)
SUPERTUX2_DEPENDENCIES += libgl libglew
SUPERTUX2_CONF_OPTS += -DENABLE_OPENGL=ON
else
SUPERTUX2_CONF_OPTS += -DENABLE_OPENGL=OFF
endif

define SUPERTUX2_INSTALL_TARGET_CMDS
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/supertux2
	touch $(TARGET_DIR)/usr/share/emulationstation/ports/supertux2/SuperTux2.game
	cp -a $(SUPERTUX2_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/supertux2
	# the game data is about 313 MB, so it is read from the roms folder instead
	rm -rf $(TARGET_DIR)/usr/share/supertux2
	ln -sf /userdata/roms/ports/supertux2 $(TARGET_DIR)/usr/share/supertux2
	# copy binaries
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/supertux2 $(TARGET_DIR)/usr/bin/supertux2
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
