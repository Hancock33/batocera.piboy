################################################################################
#
# uzdoom
#
################################################################################
# Version: Commits on Dec 12, 2026
UZDOOM_VERSION = e80264406d2f6d6f4995a387dd2e39aabaa350d2
UZDOOM_SITE = https://github.com/UZDoom/UZDoom.git
UZDOOM_SITE_METHOD = git
UZDOOM_LICENSE = GPL-3.0
UZDOOM_DEPENDENCIES = bzip2 fluidsynth libvpx openal sdl2 webp zmusic
UZDOOM_DEPENDENCIES += host-uzdoom

UZDOOM_SUPPORTS_IN_SOURCE_BUILD = NO
$(eval $(call register,uzdoom.emulator.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY,x86.uzdoom.emulator.yml))
# Vulkan without x86
$(eval $(call register-ifeq,$(BR2_PACKAGE_BATOCERA_VULKAN)$(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y,vulkan.uzdoom.emulator.yml))

# We need the tools from the host package to build the target package
HOST_UZDOOM_DEPENDENCIES = bzip2 zlib
HOST_UZDOOM_DEPENDENCIES += host-webp
HOST_UZDOOM_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
HOST_UZDOOM_CONF_OPTS += -DSKIP_INSTALL_ALL=ON
HOST_UZDOOM_CONF_OPTS += -DTOOLS_ONLY=ON
HOST_UZDOOM_CONF_OPTS += -DZMUSIC_SYSTEM_INSTALL=ON
HOST_UZDOOM_SUPPORTS_IN_SOURCE_BUILD = NO

define HOST_UZDOOM_INSTALL_CMDS
	# Skip install as we only need `ImportExecutables.cmake` from the build directory.
endef

UZDOOM_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
UZDOOM_CONF_OPTS += -DFORCE_CROSSCOMPILE=ON
UZDOOM_CONF_OPTS += -DIMPORT_EXECUTABLES=$(HOST_UZDOOM_BUILDDIR)/ImportExecutables.cmake
UZDOOM_CONF_OPTS += -DINSTALL_PK3_PATH="/usr/share/uzdoom"
UZDOOM_CONF_OPTS += -DINSTALL_SOUNDFONT_PATH="/usr/share/uzdoom"
UZDOOM_CONF_OPTS += -DNO_GTK=ON
UZDOOM_CONF_OPTS += -DNO_SDL_JOYSTICK=OFF

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
    ifeq ($(BR2_PACKAGE_XSERVER_XORG_SERVER),y)
        UZDOOM_DEPENDENCIES += vulkan-headers vulkan-loader xlib_libX11
        UZDOOM_CONF_OPTS += -DHAVE_VULKAN=ON
        UZDOOM_CONF_OPTS += -DVULKAN_USE_XLIB=ON -DVULKAN_USE_WAYLAND=OFF
    else ifeq ($(BR2_PACKAGE_WAYLAND),y)
        UZDOOM_DEPENDENCIES += vulkan-headers vulkan-loader wayland
        UZDOOM_CONF_OPTS += -DHAVE_VULKAN=ON
        UZDOOM_CONF_OPTS += -DVULKAN_USE_XLIB=OFF -DVULKAN_USE_WAYLAND=ON
    else
        UZDOOM_CONF_OPTS += -DHAVE_VULKAN=OFF
    endif
else
    UZDOOM_CONF_OPTS += -DHAVE_VULKAN=OFF
endif

UZDOOM_CONF_OPTS += -DHAVE_GLES2=ON
UZDOOM_DEPENDENCIES += libgles
ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
    UZDOOM_DEPENDENCIES += libgl
endif

define UZDOOM_INSTALL
	$(TARGET_STRIP) $(TARGET_DIR)/usr/bin/uzdoom
	mv $(TARGET_DIR)/usr/bin/uzdoom $(TARGET_DIR)/usr/share/uzdoom/uzdoom
endef

UZDOOM_POST_INSTALL_TARGET_HOOKS += UZDOOM_INSTALL

$(eval $(cmake-package))
$(eval $(host-cmake-package))
$(eval $(emulator-info-package))
