################################################################################
#
# eden
#
################################################################################
# Version: Commits on Dec 30, 2026
EDEN_VERSION = b0af49172778b3a99fde10f8d164c0a2b88e4b00
EDEN_SITE = https://git.eden-emu.dev/eden-emu/eden
EDEN_SITE_METHOD = git
EDEN_LICENSE = GPL-3.0+
EDEN_LICENSE_FILES = LICENSE.txt
EDEN_DEPENDENCIES += boost cubeb enet ffmpeg libusb lz4
EDEN_DEPENDENCIES += openssl opus qt6base qt6charts sdl3 spirv-headers
EDEN_DEPENDENCIES += vulkan-headers vulkan-loader vulkan-utility-libraries zlib zstd
EDEN_DEPENDENCIES += host-glslang
EDEN_EMULATOR_INFO = eden.emulator.yml

EDEN_SUPPORTS_IN_SOURCE_BUILD = NO

EDEN_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
EDEN_CONF_OPTS += -DDYNARMIC_TESTS=OFF
EDEN_CONF_OPTS += -DENABLE_QT_TRANSLATION=OFF
EDEN_CONF_OPTS += -DENABLE_UPDATE_CHECKER=OFF
EDEN_CONF_OPTS += -DENABLE_WEB_SERVICE=ON
EDEN_CONF_OPTS += -DENABLE_WERROR=OFF
EDEN_CONF_OPTS += -DQuaZip-Qt6_FORCE_BUNDLED=ON
EDEN_CONF_OPTS += -DUSE_DISCORD_PRESENCE=OFF
EDEN_CONF_OPTS += -DYUZU_CMD=OFF
EDEN_CONF_OPTS += -DYUZU_ROOM=OFF
EDEN_CONF_OPTS += -DYUZU_TESTS=OFF
EDEN_CONF_OPTS += -DYUZU_USE_BUNDLED_FFMPEG=OFF
EDEN_CONF_OPTS += -DYUZU_USE_BUNDLED_OPENSSL=OFF
EDEN_CONF_OPTS += -DYUZU_USE_BUNDLED_QT=OFF
EDEN_CONF_OPTS += -DYUZU_USE_BUNDLED_SDL3=OFF
EDEN_CONF_OPTS += -DYUZU_USE_BUNDLED_SIRIT=OFF

# CPMUtil dependencies, fetched at the versions pinned in cpmfile.json
EDEN_SUBPROJECTS = gamemode hydrocarbon jacinth openssl openssl-cmake quazip reshade simpleini
EDEN_SUBPROJECTS += sirit tzdb vulkan-memory-allocator xbyak zbic

define EDEN_GET_SUBPROJECTS
	$(BR2_EXTERNAL_BATOCERA_PATH)/scripts/dev/fetch_cpm_subprojects.py $(@D) $(EDEN_DL_DIR)/subprojects $(EDEN_SUBPROJECTS)
endef

EDEN_PRE_PATCH_HOOKS += EDEN_GET_SUBPROJECTS

define EDEN_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/bin/eden $(TARGET_DIR)/usr/bin/eden
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
