################################################################################
#
# supertux2
#
################################################################################
# Version: Commits on Dec 18, 2026
SUPERTUX2_VERSION = 12c499b8bdc5bb6158f819d61e2db105f82a4b08
SUPERTUX2_SITE = https://github.com/SuperTux/supertux.git
SUPERTUX2_SITE_METHOD = git
SUPERTUX2_GIT_SUBMODULES = YES

SUPERTUX2_SUPPORTS_IN_SOURCE_BUILD = NO

# Supertux itself is GPL-3.0+, but it bundles a few libraries with different
# licences (sexp-cpp, squirrel, tinygettext) which are linked statically.
SUPERTUX2_LICENSE = GPL-3.0+ (code), CC-BY-SA-2.0, CC-BY-SA-3.0, CC-BY-SA-4.0, GPL-2.0+ (images music sounds)
SUPERTUX2_LICENSE_FILES = LICENSE.txt data/AUTHORS
SUPERTUX2_EMULATOR_INFO = supertux2.emulator.yml
SUPERTUX2_DEPENDENCIES = boost freetype libcurl libogg libpng libvorbis
SUPERTUX2_DEPENDENCIES += openal physfs sdl3 sdl3_image zlib
SUPERTUX2_DEPENDENCIES += host-pkgconf

SUPERTUX2_CONF_OPTS += -DBUILD_DOCUMENTATION=OFF
SUPERTUX2_CONF_OPTS += -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF
SUPERTUX2_CONF_OPTS += -DINSTALL_SUBDIR_BIN="bin"
SUPERTUX2_CONF_OPTS += -DINSTALL_SUBDIR_SHARE="share/supertux2"
SUPERTUX2_CONF_OPTS += -DSUPERTUX_PCH=OFF

define SUPERTUX2_INSTALL_TARGET_CMDS
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/supertux2
	touch $(TARGET_DIR)/usr/share/emulationstation/ports/supertux2/SuperTux2.game
	cp -a $(SUPERTUX2_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/supertux2
	ln -sf /userdata/roms/ports/supertux2 $(TARGET_DIR)/usr/share/supertux2
	# copy binaries
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/supertux2 $(TARGET_DIR)/usr/bin/supertux2
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
