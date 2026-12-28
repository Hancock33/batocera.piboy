################################################################################
#
# solarus-engine
#
################################################################################
# Version: Commits on Sept 08, 2026
SOLARUS_ENGINE_VERSION = v2.1.4
SOLARUS_ENGINE_SITE = $(call gitlab,solarus-games,solarus,$(SOLARUS_ENGINE_VERSION))
SOLARUS_ENGINE_LICENSE = GPL-3.0 (code), CC-BY-SA-4.0 (Solarus logos and icons), CC-BY-SA-3.0 (GUI icons)
SOLARUS_ENGINE_LICENSE_FILES = license license-details.md
SOLARUS_ENGINE_DEPENDENCIES = batocera-luajit glm libmodplug libogg libpng libvorbis
SOLARUS_ENGINE_DEPENDENCIES += openal physfs sdl2 sdl2_image sdl2_ttf
SOLARUS_ENGINE_EMULATOR_INFO = solarus.emulator.yml

SOLARUS_ENGINE_INSTALL_STAGING = YES

SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_BASE_WRITE_DIR=/userdata/saves
SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_TESTS=OFF
SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_USE_LUAJIT=ON
SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_WRITE_DIR=solarus

# Linked whenever CMake finds it, so make sure it is built first
ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
SOLARUS_ENGINE_DEPENDENCIES += libgl
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGLES),y)
SOLARUS_ENGINE_DEPENDENCIES += libgles
endif

ifeq ($(BR2_x86_64)$(BR2_PACKAGE_HAS_LIBGL),yy)
SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_GL_ES=OFF
else ifeq ($(BR2_PACKAGE_HAS_LIBGLES),y)
SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_GL_ES=ON
else
SOLARUS_ENGINE_CONF_OPTS += -DSOLARUS_GL_ES=OFF
endif

$(eval $(cmake-package))
$(eval $(emulator-info-package))
