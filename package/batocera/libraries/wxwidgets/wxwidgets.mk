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
WXWIDGETS_DEPENDENCIES = cairo expat gdk-pixbuf jpeg libgl libcurl libglib2 libglu libgtk3
WXWIDGETS_DEPENDENCIES += libpng pango zlib
WXWIDGETS_DEPENDENCIES += host-libgtk3

WXWIDGETS_SUPPORTS_IN_SOURCE_BUILD = NO
WXWIDGETS_INSTALL_STAGING = YES

WXWIDGETS_CONF_OPTS += -DwxBUILD_PRECOMP=OFF

# Used by cemu and xenia-edge. Anything they do not need is off, so that the result
# does not depend on which libraries happen to be in staging.
WXWIDGETS_CONF_OPTS += -DwxUSE_APPINDICATOR=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_EXPAT=sys
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBGNOMEVFS=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBJPEG=sys
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBLZMA=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBMSPACK=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBNOTIFY=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBPNG=sys
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBSDL=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBTIFF=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_LIBWEBP=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_MEDIACTRL=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_NANOSVG=builtin
WXWIDGETS_CONF_OPTS += -DwxUSE_REGEX=builtin
WXWIDGETS_CONF_OPTS += -DwxUSE_SECRETSTORE=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_SPELLCHECK=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_UIACTIONSIMULATOR=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_WEBREQUEST=ON
WXWIDGETS_CONF_OPTS += -DwxUSE_WEBREQUEST_CURL=ON
WXWIDGETS_CONF_OPTS += -DwxUSE_WEBVIEW=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_XTEST=OFF
WXWIDGETS_CONF_OPTS += -DwxUSE_ZLIB=sys

# major.minor of the version, e.g. v3.3.4 -> 3.3
WXWIDGETS_SERIES = $(subst $(space),.,$(wordlist 1,2,$(subst ., ,$(patsubst v%,%,$(WXWIDGETS_VERSION)))))

ifeq ($(BR2_PACKAGE_AT_SPI2_CORE),y)
WXWIDGETS_DEPENDENCIES += at-spi2-core
endif

ifeq ($(BR2_PACKAGE_FONTCONFIG),y)
WXWIDGETS_DEPENDENCIES += fontconfig
endif

ifeq ($(BR2_PACKAGE_HAS_LIBEGL),y)
WXWIDGETS_DEPENDENCIES += libegl
endif

ifeq ($(BR2_PACKAGE_LIBXKBCOMMON),y)
WXWIDGETS_DEPENDENCIES += libxkbcommon
endif

ifeq ($(BR2_PACKAGE_WAYLAND),y)
WXWIDGETS_CONF_OPTS += -DwxUSE_WAYLAND=ON
WXWIDGETS_DEPENDENCIES += wayland wayland-protocols
else
WXWIDGETS_CONF_OPTS += -DwxUSE_WAYLAND=OFF
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBSM),y)
WXWIDGETS_DEPENDENCIES += xlib_libSM
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBX11),y)
WXWIDGETS_DEPENDENCIES += xlib_libX11
endif

define WXWIDGETS_FIXUP_WXWIDGET_CONFIG
	# Explicitly target the version we want
	ln -sf $(STAGING_DIR)/usr/lib/wx/config/gtk3-unicode-$(WXWIDGETS_SERIES) $(STAGING_DIR)/usr/bin/wx-config
	$(SED) 's%^prefix=.*%prefix=$(STAGING_DIR)/usr%'		$(STAGING_DIR)/usr/bin/wx-config
	$(SED) 's%^exec_prefix=.*%exec_prefix=$${prefix}%'		$(STAGING_DIR)/usr/bin/wx-config
endef

WXWIDGETS_POST_INSTALL_STAGING_HOOKS += WXWIDGETS_FIXUP_WXWIDGET_CONFIG

$(eval $(cmake-package))
