################################################################################
#
# arcadeduck
#
################################################################################
# Version: Commits on Dec 19, 2026
ARCADEDUCK_VERSION = 4adeb1f435a40474991caf0e175ff4d25f2cc437
ARCADEDUCK_BRANCH = dev
ARCADEDUCK_SITE = $(call github,StillJC,ArcadeDuck,$(ARCADEDUCK_VERSION))
ARCADEDUCK_LICENSE = GPL-3.0
ARCADEDUCK_LICENSE_FILES = LICENSE
ARCADEDUCK_DEPENDENCIES += cpuinfo dbus ecm ffmpeg fmt freetype jpeg libbacktrace
ARCADEDUCK_DEPENDENCIES += libcurl libpng libsoundtouch minizip-zlib plutosvg qt6base qt6svg qt6tools
ARCADEDUCK_DEPENDENCIES += sdl2 shaderc spirv-cross udev webp xxhash zlib zstd
ARCADEDUCK_DEPENDENCIES += host-clang host-pkgconf
ARCADEDUCK_EMULATOR_INFO = arcadeduck.emulator.yml

ARCADEDUCK_SUPPORTS_IN_SOURCE_BUILD = NO

ARCADEDUCK_CONF_OPTS += -DBUILD_QT_FRONTEND=ON
ARCADEDUCK_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE
ARCADEDUCK_CONF_OPTS += -DENABLE_DISCORD_PRESENCE=OFF
ARCADEDUCK_CONF_OPTS += -DUSE_PLUTOSVG=ON
ARCADEDUCK_CONF_OPTS += -DUSE_SYSTEM_LIBS=ON

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
ARCADEDUCK_DEPENDENCIES += qt6wayland wayland
ARCADEDUCK_CONF_OPTS += -DENABLE_WAYLAND=ON
else
ARCADEDUCK_CONF_OPTS += -DENABLE_WAYLAND=OFF
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
ARCADEDUCK_DEPENDENCIES += xlib_libX11 xlib_libXrandr
ARCADEDUCK_CONF_OPTS += -DENABLE_X11=ON
else
ARCADEDUCK_CONF_OPTS += -DENABLE_X11=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
ARCADEDUCK_CONF_OPTS += -DENABLE_VULKAN=ON
else
ARCADEDUCK_CONF_OPTS += -DENABLE_VULKAN=OFF
endif

# the tarball has no git history for gen_scmversion.sh
ARCADEDUCK_BUILD_ENV += ARCADEDUCK_CI_BUILD=420

# resources and translations are found next to the binary
define ARCADEDUCK_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/arcadeduck
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/bin/arcadeduck-qt $(TARGET_DIR)/usr/bin/arcadeduck/arcadeduck-qt
	cp -r $(@D)/buildroot-build/bin/resources $(TARGET_DIR)/usr/bin/arcadeduck/
	if [ -d $(@D)/buildroot-build/bin/translations ]; then \
		cp -r $(@D)/buildroot-build/bin/translations $(TARGET_DIR)/usr/bin/arcadeduck/; \
	fi
	rm -f $(TARGET_DIR)/usr/bin/arcadeduck/resources/gamecontrollerdb.txt
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
