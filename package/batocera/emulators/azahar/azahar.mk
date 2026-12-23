################################################################################
#
# azahar
#
################################################################################
# Version: Commits on Dec 15, 2026
AZAHAR_VERSION = 2128.0-alpha1
AZAHAR_SITE = https://github.com/azahar-emu/azahar.git
AZAHAR_SITE_METHOD = git
AZAHAR_GIT_SUBMODULES = YES
AZAHAR_LICENSE = GPL-3.0+
AZAHAR_DEPENDENCIES += boost cubeb fdk-aac ffmpeg fmt openal sdl2

AZAHAR_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(call register,azahar.emulator.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_VULKAN,graphics.azahar.emulator.yml))

AZAHAR_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
AZAHAR_CONF_OPTS += -DCITRA_WARNINGS_AS_ERRORS=OFF
AZAHAR_CONF_OPTS += -DDYNARMIC_WARNINGS_AS_ERRORS=OFF
AZAHAR_CONF_OPTS += -DENABLE_DISCORD_RPC=OFF
AZAHAR_CONF_OPTS += -DENABLE_LTO=ON
AZAHAR_CONF_OPTS += -DENABLE_OPENAL=OFF
AZAHAR_CONF_OPTS += -DENABLE_ROOM=OFF
AZAHAR_CONF_OPTS += -DENABLE_ROOM_STANDALONE=OFF
AZAHAR_CONF_OPTS += -DENABLE_SDL2=ON
AZAHAR_CONF_OPTS += -DENABLE_SOFTWARE_RENDERER=ON
AZAHAR_CONF_OPTS += -DENABLE_TESTS=OFF
AZAHAR_CONF_OPTS += -DENABLE_WEB_SERVICE=OFF
AZAHAR_CONF_OPTS += -DUSE_SYSTEM_BOOST=ON
AZAHAR_CONF_OPTS += -DUSE_SYSTEM_CUBEB=ON
AZAHAR_CONF_OPTS += -DUSE_SYSTEM_OPENAL=ON
AZAHAR_CONF_OPTS += -DUSE_SYSTEM_SDL2=ON

ifeq ($(BR2_X86_CPU_HAS_SSE42),y)
AZAHAR_CONF_OPTS += -DENABLE_SSE42=ON
else
AZAHAR_CONF_OPTS += -DENABLE_SSE42=OFF
endif

ifeq ($(BR2_PACKAGE_QT6),y)
AZAHAR_DEPENDENCIES += qt6base qt6multimedia qt6tools
AZAHAR_CONF_OPTS += -DENABLE_QT=ON
AZAHAR_CONF_OPTS += -DENABLE_QT_TRANSLATION=ON
AZAHAR_CONF_OPTS += -DENABLE_QT_UPDATE_CHECKER=OFF
else
AZAHAR_CONF_OPTS += -DENABLE_QT=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
AZAHAR_CONF_OPTS += -DENABLE_VULKAN=ON
AZAHAR_DEPENDENCIES += vulkan-headers vulkan-loader
else
AZAHAR_CONF_OPTS += -DENABLE_VULKAN=OFF
endif

define AZAHAR_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/bin/Release/azahar $(TARGET_DIR)/usr/bin/azahar
endef

define AZAHAR_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(AZAHAR_PKGDIR)/3ds.azahar.keys
endef

AZAHAR_POST_INSTALL_TARGET_HOOKS = AZAHAR_EVMAPY

# the git download has no .git: without these the revision is UNKNOWN and no savestate loads
define AZAHAR_GIT_VER
	$(BR2_GIT) -C $(AZAHAR_DL_DIR)/git rev-parse "refs/tags/$(AZAHAR_VERSION)^{commit}" \
		> $(@D)/GIT-COMMIT
	echo $(AZAHAR_VERSION) > $(@D)/GIT-TAG
endef

AZAHAR_POST_EXTRACT_HOOKS += AZAHAR_GIT_VER

$(eval $(cmake-package))
$(eval $(emulator-info-package))
