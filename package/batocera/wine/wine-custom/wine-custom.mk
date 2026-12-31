################################################################################
#
# wine-custom
#
################################################################################
# Version: Commits on Dec 19, 2026
WINE_CUSTOM_VERSION = 12.0rc3
WINE_CUSTOM_SITE = $(call github,Hancock33,wine-tkg-batocera,$(WINE_CUSTOM_VERSION))
WINE_CUSTOM_LICENSE = LGPL-2.1+
WINE_CUSTOM_LICENSE_FILES = COPYING.LIB LICENSE
WINE_CUSTOM_DEPENDENCIES = host-bison host-flex host-wine-custom
WINE_CUSTOM_EMULATOR_INFO = wine-custom.wine.core.yml wine-custom.mugen.core.yml
# clang does not support -mabi=ms, which wine needs without mingw
WINE_CUSTOM_USE_GCC = YES

WINE_CUSTOM_SELINUX_MODULES = wine
HOST_WINE_CUSTOM_DEPENDENCIES = host-bison host-flex

define WINE_CUSTOM_AUTOGEN
	# Autotools generation
	cd $(@D) && ./tools/make_requests
	cd $(@D) && ./tools/make_specfiles
	cd $(@D) && ./dlls/winevulkan/make_vulkan && rm -rf dlls/winevulkan/vk-*.xml
	cd $(@D) && autoreconf -fiv
endef
WINE_CUSTOM_PRE_CONFIGURE_HOOKS += WINE_CUSTOM_AUTOGEN
HOST_WINE_CUSTOM_PRE_CONFIGURE_HOOKS += WINE_CUSTOM_AUTOGEN

# Wine needs its own directory structure and tools for cross compiling
WINE_CUSTOM_CONF_OPTS += --exec-prefix=/usr/wine/wine-custom
WINE_CUSTOM_CONF_OPTS += --prefix=/usr/wine/wine-custom
WINE_CUSTOM_CONF_OPTS += --with-wine-tools=$(BUILD_DIR)/host-wine-custom-$(WINE_CUSTOM_VERSION)

WINE_CUSTOM_CONF_OPTS += --disable-tests
WINE_CUSTOM_CONF_OPTS += --without-capi
WINE_CUSTOM_CONF_OPTS += --without-coreaudio
WINE_CUSTOM_CONF_OPTS += --without-gettext
WINE_CUSTOM_CONF_OPTS += --without-gettextpo
WINE_CUSTOM_CONF_OPTS += --without-gphoto
WINE_CUSTOM_CONF_OPTS += --without-mingw
WINE_CUSTOM_CONF_OPTS += --without-opencl
WINE_CUSTOM_CONF_OPTS += --without-oss

ifeq ($(BR2_x86_64),y)
WINE_CUSTOM_CONF_OPTS += --enable-tools
WINE_CUSTOM_CONF_OPTS += --enable-win64
else
WINE_CUSTOM_CONF_OPTS += --disable-win64
endif

# Wine uses a wrapper around gcc, and uses the value of --host to
# construct the filename of the gcc to call.  But for external
# toolchains, the GNU_TARGET_NAME tuple that we construct from our
# internal variables may differ from the actual gcc prefix for the
# external toolchains. So, we have to override whatever the gcc
# wrapper believes the real gcc is named, and force the tuple of
# the external toolchain, not the one we compute in GNU_TARGET_NAME.
ifeq ($(BR2_TOOLCHAIN_EXTERNAL),y)
WINE_CUSTOM_CONF_OPTS += TARGETFLAGS="-b $(TOOLCHAIN_EXTERNAL_PREFIX)"
endif

ifeq ($(BR2_PACKAGE_ALSA_LIB),y)
WINE_CUSTOM_CONF_OPTS += --with-alsa
WINE_CUSTOM_DEPENDENCIES += alsa-lib
else
WINE_CUSTOM_CONF_OPTS += --without-alsa
endif

ifeq ($(BR2_PACKAGE_CUPS),y)
WINE_CUSTOM_CONF_OPTS += --with-cups
WINE_CUSTOM_DEPENDENCIES += cups
WINE_CUSTOM_CONF_ENV += CUPS_CONFIG=$(STAGING_DIR)/usr/bin/cups-config
else
WINE_CUSTOM_CONF_OPTS += --without-cups
endif

ifeq ($(BR2_PACKAGE_DBUS),y)
WINE_CUSTOM_CONF_OPTS += --with-dbus
WINE_CUSTOM_DEPENDENCIES += dbus
else
WINE_CUSTOM_CONF_OPTS += --without-dbus
endif

ifeq ($(BR2_PACKAGE_FONTCONFIG),y)
WINE_CUSTOM_CONF_OPTS += --with-fontconfig
WINE_CUSTOM_DEPENDENCIES += fontconfig
else
WINE_CUSTOM_CONF_OPTS += --without-fontconfig
endif

# To support freetype in wine we also need freetype in host-wine for the cross compiling tools
ifeq ($(BR2_PACKAGE_FREETYPE),y)
WINE_CUSTOM_CONF_OPTS += --with-freetype
HOST_WINE_CUSTOM_CONF_OPTS += --with-freetype
WINE_CUSTOM_DEPENDENCIES += freetype
HOST_WINE_CUSTOM_DEPENDENCIES += host-freetype
WINE_CUSTOM_CONF_ENV += FREETYPE_CONFIG=$(STAGING_DIR)/usr/bin/freetype-config
else
WINE_CUSTOM_CONF_OPTS += --without-freetype
HOST_WINE_CUSTOM_CONF_OPTS += --without-freetype
endif

ifeq ($(BR2_PACKAGE_GNUTLS),y)
WINE_CUSTOM_CONF_OPTS += --with-gnutls
WINE_CUSTOM_DEPENDENCIES += gnutls
else
WINE_CUSTOM_CONF_OPTS += --without-gnutls
endif

# gstreamer is never a dependency, so keep configure from picking it up
WINE_CUSTOM_CONF_OPTS += --without-gstreamer

ifeq ($(BR2_PACKAGE_FFMPEG),y)
WINE_CUSTOM_CONF_OPTS += --with-ffmpeg
WINE_CUSTOM_DEPENDENCIES += ffmpeg
else
WINE_CUSTOM_CONF_OPTS += --without-ffmpeg
endif

ifeq ($(BR2_PACKAGE_HWLOC),y)
WINE_CUSTOM_CONF_OPTS += --with-hwloc
WINE_CUSTOM_DEPENDENCIES += hwloc
else
WINE_CUSTOM_CONF_OPTS += --without-hwloc
endif

ifeq ($(BR2_PACKAGE_PCSC_LITE),y)
WINE_CUSTOM_CONF_OPTS += --with-pcsclite
WINE_CUSTOM_DEPENDENCIES += pcsc-lite
else
WINE_CUSTOM_CONF_OPTS += --without-pcsclite
endif

ifeq ($(BR2_PACKAGE_LIBVA),y)
WINE_CUSTOM_CONF_OPTS += --with-va
WINE_CUSTOM_DEPENDENCIES += libva
else
WINE_CUSTOM_CONF_OPTS += --without-va
endif

ifeq ($(BR2_PACKAGE_WAYLAND)$(BR2_PACKAGE_LIBXKBCOMMON),yy)
WINE_CUSTOM_CONF_OPTS += --with-wayland
WINE_CUSTOM_DEPENDENCIES += libxkbcommon wayland
else
WINE_CUSTOM_CONF_OPTS += --without-wayland
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
WINE_CUSTOM_CONF_OPTS += --with-opengl
WINE_CUSTOM_DEPENDENCIES += libgl
else
WINE_CUSTOM_CONF_OPTS += --without-opengl
endif

ifeq ($(BR2_PACKAGE_LIBKRB5),y)
WINE_CUSTOM_CONF_OPTS += --with-krb5
WINE_CUSTOM_DEPENDENCIES += libkrb5
else
WINE_CUSTOM_CONF_OPTS += --without-krb5
endif

ifeq ($(BR2_PACKAGE_LIBPCAP),y)
WINE_CUSTOM_CONF_OPTS += --with-pcap
WINE_CUSTOM_DEPENDENCIES += libpcap
else
WINE_CUSTOM_CONF_OPTS += --without-pcap
endif

ifeq ($(BR2_PACKAGE_LIBUSB),y)
WINE_CUSTOM_CONF_OPTS += --with-usb
WINE_CUSTOM_DEPENDENCIES += libusb
else
WINE_CUSTOM_CONF_OPTS += --without-usb
endif

ifeq ($(BR2_PACKAGE_LIBV4L),y)
WINE_CUSTOM_CONF_OPTS += --with-v4l2
WINE_CUSTOM_DEPENDENCIES += libv4l
else
WINE_CUSTOM_CONF_OPTS += --without-v4l2
endif

ifeq ($(BR2_PACKAGE_PULSEAUDIO),y)
WINE_CUSTOM_CONF_OPTS += --with-pulse
WINE_CUSTOM_DEPENDENCIES += pulseaudio
else
WINE_CUSTOM_CONF_OPTS += --without-pulse
endif

ifeq ($(BR2_PACKAGE_SAMBA4),y)
WINE_CUSTOM_CONF_OPTS += --with-netapi
WINE_CUSTOM_DEPENDENCIES += samba4
else
WINE_CUSTOM_CONF_OPTS += --without-netapi
endif

ifeq ($(BR2_PACKAGE_SANE_BACKENDS),y)
WINE_CUSTOM_CONF_OPTS += --with-sane
WINE_CUSTOM_DEPENDENCIES += sane-backends
WINE_CUSTOM_CONF_ENV += SANE_CONFIG=$(STAGING_DIR)/usr/bin/sane-config
else
WINE_CUSTOM_CONF_OPTS += --without-sane
endif

ifeq ($(BR2_PACKAGE_SDL2),y)
WINE_CUSTOM_CONF_OPTS += --with-sdl
WINE_CUSTOM_DEPENDENCIES += sdl2
else
WINE_CUSTOM_CONF_OPTS += --without-sdl
endif

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
WINE_CUSTOM_CONF_OPTS += --with-udev
WINE_CUSTOM_DEPENDENCIES += udev
else
WINE_CUSTOM_CONF_OPTS += --without-udev
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
WINE_CUSTOM_CONF_OPTS += --with-vulkan
WINE_CUSTOM_DEPENDENCIES += vulkan-headers vulkan-loader
else
WINE_CUSTOM_CONF_OPTS += --without-vulkan
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBX11),y)
WINE_CUSTOM_CONF_OPTS += --with-x
WINE_CUSTOM_DEPENDENCIES += xlib_libX11
else
WINE_CUSTOM_CONF_OPTS += --without-x
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXCOMPOSITE),y)
WINE_CUSTOM_CONF_OPTS += --with-xcomposite
WINE_CUSTOM_DEPENDENCIES += xlib_libXcomposite
else
WINE_CUSTOM_CONF_OPTS += --without-xcomposite
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXCURSOR),y)
WINE_CUSTOM_CONF_OPTS += --with-xcursor
WINE_CUSTOM_DEPENDENCIES += xlib_libXcursor
else
WINE_CUSTOM_CONF_OPTS += --without-xcursor
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXEXT),y)
WINE_CUSTOM_CONF_OPTS += --with-xshape
WINE_CUSTOM_CONF_OPTS += --with-xshm
WINE_CUSTOM_DEPENDENCIES += xlib_libXext
else
WINE_CUSTOM_CONF_OPTS += --without-xshape
WINE_CUSTOM_CONF_OPTS += --without-xshm
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXFIXES),y)
WINE_CUSTOM_CONF_OPTS += --with-xfixes
WINE_CUSTOM_DEPENDENCIES += xlib_libXfixes
else
WINE_CUSTOM_CONF_OPTS += --without-xfixes
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXI),y)
WINE_CUSTOM_CONF_OPTS += --with-xinput
WINE_CUSTOM_CONF_OPTS += --with-xinput2
WINE_CUSTOM_DEPENDENCIES += xlib_libXi
else
WINE_CUSTOM_CONF_OPTS += --without-xinput
WINE_CUSTOM_CONF_OPTS += --without-xinput2
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXINERAMA),y)
WINE_CUSTOM_CONF_OPTS += --with-xinerama
WINE_CUSTOM_DEPENDENCIES += xlib_libXinerama
else
WINE_CUSTOM_CONF_OPTS += --without-xinerama
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXRANDR),y)
WINE_CUSTOM_CONF_OPTS += --with-xrandr
WINE_CUSTOM_DEPENDENCIES += xlib_libXrandr
else
WINE_CUSTOM_CONF_OPTS += --without-xrandr
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXRENDER),y)
WINE_CUSTOM_CONF_OPTS += --with-xrender
WINE_CUSTOM_DEPENDENCIES += xlib_libXrender
else
WINE_CUSTOM_CONF_OPTS += --without-xrender
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXXF86VM),y)
WINE_CUSTOM_CONF_OPTS += --with-xxf86vm
WINE_CUSTOM_DEPENDENCIES += xlib_libXxf86vm
else
WINE_CUSTOM_CONF_OPTS += --without-xxf86vm
endif

# host-gettext is essential for .po file support in host-wine wrc
ifeq ($(BR2_SYSTEM_ENABLE_NLS),y)
HOST_WINE_CUSTOM_DEPENDENCIES += host-gettext
HOST_WINE_CUSTOM_CONF_OPTS += --with-gettext
HOST_WINE_CUSTOM_CONF_OPTS += --with-gettextpo
else
HOST_WINE_CUSTOM_CONF_OPTS += --without-gettext
HOST_WINE_CUSTOM_CONF_OPTS += --without-gettextpo
endif

# Wine needs to enable 64-bit build tools on 64-bit host
ifeq ($(HOSTARCH),x86_64)
HOST_WINE_CUSTOM_CONF_OPTS += --enable-win64
endif

# Wine only needs the host tools to be built, so cut down the
# build time by building just what we need.
define HOST_WINE_CUSTOM_BUILD_CMDS
	$(HOST_MAKE_ENV) $(MAKE) -C $(@D) __tooldeps__
endef

# Wine only needs its host variant to be built, not that it is
# installed, as it uses the tools from the build directory. But
# we have no way in Buildroot to state that a host package should
# not be installed. So, just provide a noop install command.
define HOST_WINE_CUSTOM_INSTALL_CMDS
	:
endef

# We are focused on the cross compiling tools, disable everything else
HOST_WINE_CUSTOM_CONF_OPTS += --disable-tests
HOST_WINE_CUSTOM_CONF_OPTS += --disable-win16
HOST_WINE_CUSTOM_CONF_OPTS += --disable-winemenubuilder
HOST_WINE_CUSTOM_CONF_OPTS += --without-alsa
HOST_WINE_CUSTOM_CONF_OPTS += --without-capi
HOST_WINE_CUSTOM_CONF_OPTS += --without-coreaudio
HOST_WINE_CUSTOM_CONF_OPTS += --without-cups
HOST_WINE_CUSTOM_CONF_OPTS += --without-dbus
HOST_WINE_CUSTOM_CONF_OPTS += --without-ffmpeg
HOST_WINE_CUSTOM_CONF_OPTS += --without-fontconfig
HOST_WINE_CUSTOM_CONF_OPTS += --without-gnutls
HOST_WINE_CUSTOM_CONF_OPTS += --without-gphoto
HOST_WINE_CUSTOM_CONF_OPTS += --without-gssapi
HOST_WINE_CUSTOM_CONF_OPTS += --without-gstreamer
HOST_WINE_CUSTOM_CONF_OPTS += --without-hwloc
HOST_WINE_CUSTOM_CONF_OPTS += --without-krb5
HOST_WINE_CUSTOM_CONF_OPTS += --without-mingw
HOST_WINE_CUSTOM_CONF_OPTS += --without-netapi
HOST_WINE_CUSTOM_CONF_OPTS += --without-opencl
HOST_WINE_CUSTOM_CONF_OPTS += --without-opengl
HOST_WINE_CUSTOM_CONF_OPTS += --without-oss
HOST_WINE_CUSTOM_CONF_OPTS += --without-pcap
HOST_WINE_CUSTOM_CONF_OPTS += --without-pcsclite
HOST_WINE_CUSTOM_CONF_OPTS += --without-pulse
HOST_WINE_CUSTOM_CONF_OPTS += --without-sane
HOST_WINE_CUSTOM_CONF_OPTS += --without-sdl
HOST_WINE_CUSTOM_CONF_OPTS += --without-usb
HOST_WINE_CUSTOM_CONF_OPTS += --without-v4l2
HOST_WINE_CUSTOM_CONF_OPTS += --without-va
HOST_WINE_CUSTOM_CONF_OPTS += --without-vulkan
HOST_WINE_CUSTOM_CONF_OPTS += --without-wayland
HOST_WINE_CUSTOM_CONF_OPTS += --without-x
HOST_WINE_CUSTOM_CONF_OPTS += --without-xcomposite
HOST_WINE_CUSTOM_CONF_OPTS += --without-xcursor
HOST_WINE_CUSTOM_CONF_OPTS += --without-xfixes
HOST_WINE_CUSTOM_CONF_OPTS += --without-xinerama
HOST_WINE_CUSTOM_CONF_OPTS += --without-xinput
HOST_WINE_CUSTOM_CONF_OPTS += --without-xinput2
HOST_WINE_CUSTOM_CONF_OPTS += --without-xrandr
HOST_WINE_CUSTOM_CONF_OPTS += --without-xrender
HOST_WINE_CUSTOM_CONF_OPTS += --without-xshape
HOST_WINE_CUSTOM_CONF_OPTS += --without-xshm
HOST_WINE_CUSTOM_CONF_OPTS += --without-xxf86vm

# Cleanup final directory
define WINE_CUSTOM_REMOVE_INCLUDES_HOOK
	rm -Rf $(TARGET_DIR)/usr/wine/wine-custom/include
endef

WINE_CUSTOM_POST_INSTALL_TARGET_HOOKS += WINE_CUSTOM_REMOVE_INCLUDES_HOOK

# The target package uses the build directory of the host package
HOST_WINE_CUSTOM_SDK_STAMPS = NO

$(eval $(autotools-package))
$(eval $(host-autotools-package))
$(eval $(emulator-info-package))
