################################################################################
#
# xbox-xcloud-client
#
################################################################################
# Version: Commits on Jun 05, 2026
XBOX_XCLOUD_CLIENT_VERSION = v2.4.2
XBOX_XCLOUD_CLIENT_SOURCE = Greenlight-$(subst v,,$(XBOX_XCLOUD_CLIENT_VERSION)).AppImage
XBOX_XCLOUD_CLIENT_SITE = https://github.com/unknownskl/greenlight/releases/download/$(XBOX_XCLOUD_CLIENT_VERSION)
XBOX_XCLOUD_CLIENT_LICENSE = MIT
XBOX_XCLOUD_CLIENT_DEPENDENCIES += alsa-lib at-spi2-core cairo cups dbus expat libfuse libgbm
XBOX_XCLOUD_CLIENT_DEPENDENCIES += libglib2 libgtk3 libnspr libnss libxcb libxkbcommon pango udev
XBOX_XCLOUD_CLIENT_DEPENDENCIES += xlib_libX11 xlib_libXcomposite xlib_libXdamage
XBOX_XCLOUD_CLIENT_DEPENDENCIES += xlib_libXext xlib_libXfixes xlib_libXrandr zlib

define XBOX_XCLOUD_CLIENT_EXTRACT_CMDS
	cp $(XBOX_XCLOUD_CLIENT_DL_DIR)/$(XBOX_XCLOUD_CLIENT_SOURCE) $(@D)/
endef

define XBOX_XCLOUD_CLIENT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0754 $(@D)/$(XBOX_XCLOUD_CLIENT_SOURCE) $(TARGET_DIR)/usr/bin/greenlight
endef

$(eval $(generic-package))
