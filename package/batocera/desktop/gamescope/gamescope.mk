################################################################################
#
# gamescope
#
################################################################################
# Version: Commits on Dec 22, 2026
GAMESCOPE_VERSION = 3.17.4
GAMESCOPE_SITE = https://github.com/ValveSoftware/gamescope
GAMESCOPE_SITE_METHOD = git
GAMESCOPE_GIT_SUBMODULES = YES
GAMESCOPE_LICENSE = BSD-2-Clause
GAMESCOPE_LICENSE_FILES = LICENSE
GAMESCOPE_EMULATOR_INFO = gamescope._shared.emulator.yml gamescope._emulators.emulator.yml

ifeq ($(BR2_PACKAGE_GAMESCOPE_WSI_LAYER_ONLY),y)
GAMESCOPE_DEPENDENCIES += glm libxcb stb vulkan-headers vulkan-loader wayland wayland-protocols
GAMESCOPE_DEPENDENCIES += xlib_libX11

GAMESCOPE_CONF_OPTS += -Denable_gamescope=false
GAMESCOPE_CONF_OPTS += -Denable_gamescope_wsi_layer=true
GAMESCOPE_CONF_OPTS += -Denable_openvr_support=false
GAMESCOPE_CONF_OPTS += -Denable_tests=false
GAMESCOPE_CONF_OPTS += -Denable_zenity=false
GAMESCOPE_CONF_OPTS += -Dpipewire=disabled
else
GAMESCOPE_DEPENDENCIES += batocera-luajit glm hwdata libcap libdecor libdisplay-info libinput
GAMESCOPE_DEPENDENCIES += libxkbcommon pixman stb udev vulkan-headers vulkan-loader wayland
GAMESCOPE_DEPENDENCIES += wayland-protocols wlroots xlib_libX11 xlib_libXcomposite xlib_libXcursor
GAMESCOPE_DEPENDENCIES += xlib_libXdamage xlib_libXext xlib_libXfixes xlib_libXi xlib_libXmu
GAMESCOPE_DEPENDENCIES += xlib_libXrender xlib_libXres xlib_libXtst xlib_libXxf86vm xwayland
GAMESCOPE_DEPENDENCIES += host-glslang

# vkroots is header-only and gamescope refuses to build without its own copy
GAMESCOPE_CONF_OPTS += -Davif_screenshots=disabled
GAMESCOPE_CONF_OPTS += -Dbenchmark=disabled
GAMESCOPE_CONF_OPTS += -Ddrm_backend=disabled
GAMESCOPE_CONF_OPTS += -Denable_openvr_support=false
GAMESCOPE_CONF_OPTS += -Denable_tests=false
GAMESCOPE_CONF_OPTS += -Denable_zenity=false
GAMESCOPE_CONF_OPTS += -Dinput_emulation=disabled
GAMESCOPE_CONF_OPTS += -Dpipewire=disabled
GAMESCOPE_CONF_OPTS += -Drt_cap=enabled
GAMESCOPE_CONF_OPTS += -Dsdl2_backend=disabled

# the control centre changes the running game's settings through it
define GAMESCOPE_INSTALL_CONTROL_SCRIPT
	$(INSTALL) -D -m 0755 $(GAMESCOPE_PKGDIR)/batocera-gamescope $(TARGET_DIR)/usr/bin/batocera-gamescope
endef
GAMESCOPE_POST_INSTALL_TARGET_HOOKS += GAMESCOPE_INSTALL_CONTROL_SCRIPT
endif

$(eval $(meson-package))
$(eval $(emulator-info-package))
