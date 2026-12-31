################################################################################
#
# uzdoom
#
################################################################################
# Version: Commits on Dec 30, 2026
UZDOOM_VERSION = 85237e7b707954bbbeb05784a9767e0949e78aa5
UZDOOM_SITE = $(call github,UZDoom,UZDoom,$(UZDOOM_VERSION))
UZDOOM_LICENSE = GPL-3.0
UZDOOM_DEPENDENCIES = alsa-lib bzip2 libgles libpng libsndfile libvpx mpg123 openal
UZDOOM_DEPENDENCIES += sdl2 zlib
UZDOOM_DEPENDENCIES += host-uzdoom

UZDOOM_SUPPORTS_IN_SOURCE_BUILD = NO
$(eval $(call register,uzdoom.emulator.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY,x86.uzdoom.emulator.yml))
# Vulkan without x86
$(eval $(call register-ifeq,$(BR2_PACKAGE_BATOCERA_VULKAN)$(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y,vulkan.uzdoom.emulator.yml))

# We need the tools from the host package to build the target package
HOST_UZDOOM_DEPENDENCIES = host-bzip2
HOST_UZDOOM_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
HOST_UZDOOM_CONF_OPTS += -DTOOLS_ONLY=ON
HOST_UZDOOM_SUPPORTS_IN_SOURCE_BUILD = NO

define HOST_UZDOOM_INSTALL_CMDS
	# Skip install as we only need `ImportExecutables.cmake` from the build directory.
endef

UZDOOM_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
UZDOOM_CONF_OPTS += -DFORCE_CROSSCOMPILE=ON
UZDOOM_CONF_OPTS += -DHAVE_GLES2=ON
UZDOOM_CONF_OPTS += -DIMPORT_EXECUTABLES=$(HOST_UZDOOM_BUILDDIR)/ImportExecutables.cmake
UZDOOM_CONF_OPTS += -DINSTALL_PK3_PATH="/usr/share/uzdoom"
UZDOOM_CONF_OPTS += -DINSTALL_SOUNDFONT_PATH="/usr/share/uzdoom"
UZDOOM_CONF_OPTS += -DNO_SDL_JOYSTICK=OFF

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
ifeq ($(BR2_PACKAGE_XSERVER_XORG_SERVER),y)
UZDOOM_DEPENDENCIES += vulkan-headers vulkan-loader xlib_libX11
UZDOOM_CONF_OPTS += -DHAVE_VULKAN=ON
UZDOOM_CONF_OPTS += -DVULKAN_USE_WAYLAND=OFF
UZDOOM_CONF_OPTS += -DVULKAN_USE_XLIB=ON
else ifeq ($(BR2_PACKAGE_WAYLAND),y)
UZDOOM_DEPENDENCIES += vulkan-headers vulkan-loader wayland
UZDOOM_CONF_OPTS += -DHAVE_VULKAN=ON
UZDOOM_CONF_OPTS += -DVULKAN_USE_WAYLAND=ON
UZDOOM_CONF_OPTS += -DVULKAN_USE_XLIB=OFF
else
UZDOOM_CONF_OPTS += -DHAVE_VULKAN=OFF
endif
else
UZDOOM_CONF_OPTS += -DHAVE_VULKAN=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
UZDOOM_DEPENDENCIES += libgl
endif

define UZDOOM_INSTALL
	$(TARGET_STRIP) $(TARGET_DIR)/usr/bin/uzdoom
	mv $(TARGET_DIR)/usr/bin/uzdoom $(TARGET_DIR)/usr/share/uzdoom/uzdoom
endef

UZDOOM_POST_INSTALL_TARGET_HOOKS += UZDOOM_INSTALL

# The target package uses the build directory of the host package
HOST_UZDOOM_SDK_STAMPS = NO

$(eval $(cmake-package))
$(eval $(host-cmake-package))
$(eval $(emulator-info-package))
