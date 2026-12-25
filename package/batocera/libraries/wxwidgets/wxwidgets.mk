################################################################################
#
# wxwidgets
#
################################################################################
# Version: Commits on Dec 12, 2026
WXWIDGETS_VERSION = v3.4.0
WXWIDGETS_SITE = https://github.com/wxWidgets/wxWidgets
WXWIDGETS_SITE_METHOD = git
WXWIDGETS_GIT_SUBMODULES = YES
WXWIDGETS_LICENSE = wxWindows
WXWIDGETS_LICENSE_FILES = docs/licence.txt docs/lgpl.txt
WXWIDGETS_DEPENDENCIES = cairo gdk-pixbuf jpeg libgl libglib2 libglu libgtk3 libpng
WXWIDGETS_DEPENDENCIES += pango zlib
WXWIDGETS_DEPENDENCIES += host-libgtk3

WXWIDGETS_SUPPORTS_IN_SOURCE_BUILD = NO
WXWIDGETS_INSTALL_STAGING = YES

# major.minor of the version, e.g. v3.3.4 -> 3.3
WXWIDGETS_SERIES = $(subst $(space),.,$(wordlist 1,2,$(subst ., ,$(patsubst v%,%,$(WXWIDGETS_VERSION)))))

ifeq ($(BR2_PACKAGE_AT_SPI2_CORE),y)
WXWIDGETS_DEPENDENCIES += at-spi2-core
endif

ifeq ($(BR2_PACKAGE_EXPAT),y)
WXWIDGETS_DEPENDENCIES += expat
endif

ifeq ($(BR2_PACKAGE_FONTCONFIG),y)
WXWIDGETS_DEPENDENCIES += fontconfig
endif

ifeq ($(BR2_PACKAGE_GST1_PLUGINS_BAD),y)
WXWIDGETS_DEPENDENCIES += gst1-plugins-bad
endif

ifeq ($(BR2_PACKAGE_GSTREAMER1),y)
WXWIDGETS_DEPENDENCIES += gstreamer1
endif

ifeq ($(BR2_PACKAGE_HAS_LIBEGL),y)
WXWIDGETS_DEPENDENCIES += libegl
endif

ifeq ($(BR2_PACKAGE_LIBCURL),y)
WXWIDGETS_DEPENDENCIES += libcurl
endif

ifeq ($(BR2_PACKAGE_LIBMSPACK),y)
WXWIDGETS_DEPENDENCIES += libmspack
endif

ifeq ($(BR2_PACKAGE_LIBXKBCOMMON),y)
WXWIDGETS_DEPENDENCIES += libxkbcommon
endif

ifeq ($(BR2_PACKAGE_SDL3),y)
WXWIDGETS_DEPENDENCIES += sdl3
endif

ifeq ($(BR2_PACKAGE_TIFF),y)
WXWIDGETS_DEPENDENCIES += tiff
endif

ifeq ($(BR2_PACKAGE_WAYLAND),y)
WXWIDGETS_DEPENDENCIES += wayland
endif

ifeq ($(BR2_PACKAGE_WEBP),y)
WXWIDGETS_DEPENDENCIES += webp
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBSM),y)
WXWIDGETS_DEPENDENCIES += xlib_libSM
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBX11),y)
WXWIDGETS_DEPENDENCIES += xlib_libX11
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXTST),y)
WXWIDGETS_DEPENDENCIES += xlib_libXtst
endif

define WXWIDGETS_FIXUP_WXWIDGET_CONFIG
	# Explicitly target the version we want
	ln -sf $(STAGING_DIR)/usr/lib/wx/config/gtk3-unicode-$(WXWIDGETS_SERIES) $(STAGING_DIR)/usr/bin/wx-config
	$(SED) 's%^prefix=.*%prefix=$(STAGING_DIR)/usr%'		$(STAGING_DIR)/usr/bin/wx-config
	$(SED) 's%^exec_prefix=.*%exec_prefix=$${prefix}%'		$(STAGING_DIR)/usr/bin/wx-config
endef

WXWIDGETS_POST_INSTALL_STAGING_HOOKS += WXWIDGETS_FIXUP_WXWIDGET_CONFIG

$(eval $(cmake-package))
