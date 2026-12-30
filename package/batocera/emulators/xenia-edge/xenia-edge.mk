################################################################################
#
# xenia-edge
#
################################################################################
# Version: Commits on Dec 30, 2026
XENIA_EDGE_VERSION = ae5d45d21f05b526ea2961ba8414afd6678fab3b
XENIA_EDGE_SITE = https://github.com/has207/xenia-edge.git
XENIA_EDGE_SITE_METHOD = git
XENIA_EDGE_GIT_SUBMODULES = YES
# Skip the FidelityFX sample submodules (1.6GB), only the headers are used
XENIA_EDGE_DL_ENV = GIT_CONFIG_COUNT=3
XENIA_EDGE_DL_ENV += GIT_CONFIG_KEY_0=submodule.sample/media/Cauldron-Media.update
XENIA_EDGE_DL_ENV += GIT_CONFIG_VALUE_0=none
XENIA_EDGE_DL_ENV += GIT_CONFIG_KEY_1=submodule.sample/libs/Cauldron.update
XENIA_EDGE_DL_ENV += GIT_CONFIG_VALUE_1=none
XENIA_EDGE_DL_ENV += GIT_CONFIG_KEY_2=submodule.sample/libs/cauldron.update
XENIA_EDGE_DL_ENV += GIT_CONFIG_VALUE_2=none
XENIA_EDGE_LICENSE = BSD-3-Clause
XENIA_EDGE_LICENSE_FILES = LICENSE
XENIA_EDGE_DEPENDENCIES += at-spi2-core cairo expat fontconfig gdk-pixbuf libcurl libgl
XENIA_EDGE_DEPENDENCIES += libglib2 libgtk3 libpng libxcb libxkbcommon lz4 pango
XENIA_EDGE_DEPENDENCIES += sdl2-gamecontrollerdb sdl3 x360db xenia-edge-patches
XENIA_EDGE_DEPENDENCIES += xenia-edge-xstorage xlib_libSM xlib_libX11 zlib
XENIA_EDGE_DEPENDENCIES += host-clang host-lld host-python3
XENIA_EDGE_EMULATOR_INFO = xenia-edge.emulator.yml

XENIA_EDGE_CONF_OPTS += -DPython3_EXECUTABLE=$(HOST_DIR)/bin/python3
XENIA_EDGE_CONF_OPTS += -DXENIA_BUILD_MISC=OFF
XENIA_EDGE_CONF_OPTS += -DXENIA_BUILD_TESTS=OFF
XENIA_EDGE_CONF_OPTS += -DXENIA_ENABLE_LTO=ON
XENIA_EDGE_CONF_OPTS += -DXENIA_ENABLE_PROFILER=OFF

XENIA_EDGE_SLANG_VERSION = 2026.8
XENIA_EDGE_SLANG_SOURCE = slang-$(XENIA_EDGE_SLANG_VERSION)-linux-$(HOSTARCH).tar.gz
XENIA_EDGE_EXTRA_DOWNLOADS = https://github.com/shader-slang/slang/releases/download/v$(XENIA_EDGE_SLANG_VERSION)/$(XENIA_EDGE_SLANG_SOURCE)

ifeq ($(BR2_PACKAGE_WAYLAND),y)
XENIA_EDGE_DEPENDENCIES += wayland
endif

define XENIA_EDGE_EXTRACT_SLANG
	upstream=$$(sed -n 's/^SLANG_VERSION = "\(.*\)"$$/\1/p' $(@D)/xenia-build.py); \
	if [ "$$upstream" != "$(XENIA_EDGE_SLANG_VERSION)" ]; then \
		echo "xenia-edge wants Slang $$upstream, set XENIA_EDGE_SLANG_VERSION to match"; \
		exit 1; \
	fi
	rm -rf $(@D)/.slang
	$(INSTALL) -d $(@D)/.slang/$(XENIA_EDGE_SLANG_VERSION)
	$(TAR) -xzf $(XENIA_EDGE_DL_DIR)/$(XENIA_EDGE_SLANG_SOURCE) \
		-C $(@D)/.slang/$(XENIA_EDGE_SLANG_VERSION)
endef
XENIA_EDGE_POST_EXTRACT_HOOKS += XENIA_EDGE_EXTRACT_SLANG

XENIA_EDGE_DATA_DIR = $(@D)/build/data_repos

# CMake builds the data in this folder into the binary
define XENIA_EDGE_ADD_DATA
	$(INSTALL) -d $(XENIA_EDGE_DATA_DIR)/game-patches
	ln -sfn $(STAGING_DIR)/usr/share/xenia-edge/patches $(XENIA_EDGE_DATA_DIR)/game-patches/patches
	$(INSTALL) -D -m 0644 $(STAGING_DIR)/usr/share/sdlcontrollerdb/gamecontrollerdb.txt $(XENIA_EDGE_DATA_DIR)/SDL_GameControllerDB/gamecontrollerdb.txt
	$(INSTALL) -D -m 0644 $(@D)/assets/game-compatibility/master.json $(XENIA_EDGE_DATA_DIR)/game-compatibility/master.json
	$(INSTALL) -D -m 0644 $(STAGING_DIR)/usr/share/x360db/games.json $(XENIA_EDGE_DATA_DIR)/x360db/games.json
	$(INSTALL) -D -m 0644 $(STAGING_DIR)/usr/share/xenia-edge/xstorage.json $(XENIA_EDGE_DATA_DIR)/xstorage/xstorage.json
endef
XENIA_EDGE_PRE_CONFIGURE_HOOKS += XENIA_EDGE_ADD_DATA

XENIA_EDGE_CONF_OPTS += -DXE_BUILD_BRANCH=batocera
XENIA_EDGE_CONF_OPTS += -DXE_BUILD_COMMIT=$(XENIA_EDGE_VERSION)

define XENIA_EDGE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/bin/Linux/xenia_edge $(TARGET_DIR)/usr/bin/xenia-edge/xenia_edge
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
