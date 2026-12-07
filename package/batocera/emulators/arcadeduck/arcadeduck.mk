################################################################################
#
# arcadeduck
#
################################################################################
# Version: Commits on Dec 07, 2026
ARCADEDUCK_VERSION = db193268b61df4c877e1c50164857e7c56f77572
ARCADEDUCK_BRANCH = dev
ARCADEDUCK_SITE = $(call github,StillJC,ArcadeDuck,$(ARCADEDUCK_VERSION))
ARCADEDUCK_LICENSE = GPL-3.0
ARCADEDUCK_LICENSE_FILES = LICENSE
ARCADEDUCK_SUPPORTS_IN_SOURCE_BUILD = NO
ARCADEDUCK_EMULATOR_INFO = arcadeduck.emulator.yml

ARCADEDUCK_DEPENDENCIES += ffmpeg libcurl ecm dbus shaderc spirv-cross
ARCADEDUCK_DEPENDENCIES += qt6base qt6tools qt6svg libbacktrace cpuinfo
ARCADEDUCK_DEPENDENCIES += libsoundtouch webp host-clang host-pkgconf
ARCADEDUCK_DEPENDENCIES += sdl2 zstd libpng jpeg freetype plutosvg
ARCADEDUCK_DEPENDENCIES += fmt xxhash minizip-zlib udev

ARCADEDUCK_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE
ARCADEDUCK_CONF_OPTS += -DBUILD_QT_FRONTEND=ON
ARCADEDUCK_CONF_OPTS += -DENABLE_DISCORD_PRESENCE=OFF
ARCADEDUCK_CONF_OPTS += -DUSE_SYSTEM_LIBS=ON
ARCADEDUCK_CONF_OPTS += -DUSE_PLUTOSVG=ON

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
    ARCADEDUCK_DEPENDENCIES += qt6wayland
    ARCADEDUCK_CONF_OPTS += -DENABLE_WAYLAND=ON
else
    ARCADEDUCK_CONF_OPTS += -DENABLE_WAYLAND=OFF
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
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
	mkdir -p $(TARGET_DIR)/usr/bin/arcadeduck
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/bin/arcadeduck-qt $(TARGET_DIR)/usr/bin/arcadeduck/arcadeduck-qt
	cp -R $(@D)/buildroot-build/bin/resources $(TARGET_DIR)/usr/bin/arcadeduck/
	if [ -d $(@D)/buildroot-build/bin/translations ]; then \
		cp -R $(@D)/buildroot-build/bin/translations $(TARGET_DIR)/usr/bin/arcadeduck/; \
	fi
	rm -f $(TARGET_DIR)/usr/bin/arcadeduck/resources/gamecontrollerdb.txt
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
