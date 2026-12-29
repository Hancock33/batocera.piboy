################################################################################
#
# lichii
#
################################################################################
# Version: Commits on Dec 29, 2026
LICHII_VERSION = build-861
LICHII_SITE = $(call github,zortos293,Lichii,$(LICHII_VERSION))
LICHII_LICENSE = GPL-3.0+
LICHII_LICENSE_FILES = LICENSE.txt
LICHII_DEPENDENCIES += boost cubeb enet ffmpeg fmt json-for-modern-cpp
LICHII_DEPENDENCIES += libusb lz4 openssl qt6base sdl3 spirv-headers
LICHII_DEPENDENCIES += vulkan-headers vulkan-loader vulkan-utility-libraries zlib zstd
LICHII_DEPENDENCIES += host-glslang
LICHII_EMULATOR_INFO = lichii.emulator.yml

LICHII_SUPPORTS_IN_SOURCE_BUILD = NO

LICHII_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
LICHII_CONF_OPTS += -DDYNARMIC_TESTS=OFF
LICHII_CONF_OPTS += -DENABLE_QT_TRANSLATION=OFF
LICHII_CONF_OPTS += -DENABLE_UPDATE_CHECKER=OFF
LICHII_CONF_OPTS += -DENABLE_WEB_SERVICE=ON
LICHII_CONF_OPTS += -DENABLE_WERROR=OFF
LICHII_CONF_OPTS += -DHTTPLIB_USE_BROTLI_IF_AVAILABLE=OFF
LICHII_CONF_OPTS += -DLICHII_CMD=OFF
LICHII_CONF_OPTS += -DLICHII_ROOM=OFF
LICHII_CONF_OPTS += -DLICHII_TESTS=OFF
LICHII_CONF_OPTS += -DLICHII_USE_BUNDLED_FFMPEG=OFF
LICHII_CONF_OPTS += -DLICHII_USE_BUNDLED_OPENSSL=OFF
LICHII_CONF_OPTS += -DLICHII_USE_BUNDLED_QT=OFF
LICHII_CONF_OPTS += -DLICHII_USE_BUNDLED_SDL3=OFF
LICHII_CONF_OPTS += -DLICHII_USE_BUNDLED_SIRIT=OFF
LICHII_CONF_OPTS += -DQuaZip-Qt6_FORCE_BUNDLED=ON
LICHII_CONF_OPTS += -DUSE_DISCORD_PRESENCE=OFF
LICHII_CONF_OPTS += -Dhttplib_FORCE_BUNDLED=ON

# CPMUtil dependencies, fetched at the versions pinned in cpmfile.json
LICHII_SUBPROJECTS = cpp-jwt frozen gamemode httplib libarchive opus quazip reshade simpleini
LICHII_SUBPROJECTS += sirit tzdb vulkan-memory-allocator xbyak xxhash xz zbic zstd

define LICHII_GET_SUBPROJECTS
	$(BR2_EXTERNAL_BATOCERA_PATH)/scripts/dev/fetch_cpm_subprojects.py $(@D) $(LICHII_DL_DIR)/subprojects $(LICHII_SUBPROJECTS)
endef

LICHII_PRE_PATCH_HOOKS += LICHII_GET_SUBPROJECTS

define LICHII_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/bin/lichii $(TARGET_DIR)/usr/bin/lichii
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
