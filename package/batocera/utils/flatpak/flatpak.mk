################################################################################
#
# flatpak
#
################################################################################
# Version: Commits on Nov 24, 2026
FLATPAK_VERSION = 1.19.4
FLATPAK_SOURCE = flatpak-$(FLATPAK_VERSION).tar.xz
FLATPAK_SITE = https://github.com/flatpak/flatpak/releases/download/$(FLATPAK_VERSION)
FLATPAK_LICENSE = LGPL-2.1+
FLATPAK_LICENSE_FILES = COPYING
FLATPAK_DEPENDENCIES += adwaita-icon-theme appstream bubblewrap gdk-pixbuf glib-networking
FLATPAK_DEPENDENCIES += hicolor-icon-theme json-glib libarchive libcap libcurl libfuse3 libglib2
FLATPAK_DEPENDENCIES += libgpgme libostree libseccomp libsoup3 libxml2 polkit xdg-dbus-proxy
FLATPAK_DEPENDENCIES += host-bison host-pkgconf host-python-pyparsing
FLATPAK_EMULATOR_INFO = flatpak.emulator.yml

FLATPAK_CONF_OPTS += -Dapi_docs=disabled
FLATPAK_CONF_OPTS += -Ddconf=disabled
FLATPAK_CONF_OPTS += -Ddocbook_docs=disabled
FLATPAK_CONF_OPTS += -Dgir=disabled
FLATPAK_CONF_OPTS += -Dinstalled_tests=false
FLATPAK_CONF_OPTS += -Dmalcontent=disabled
FLATPAK_CONF_OPTS += -Dman=disabled
FLATPAK_CONF_OPTS += -Drun_media_dir=/media
FLATPAK_CONF_OPTS += -Dselinux_module=disabled
FLATPAK_CONF_OPTS += -Dsystem_fusermount=/usr/bin/fusermount3
FLATPAK_CONF_OPTS += -Dsystem_install_dir=/userdata/saves/flatpak/binaries
FLATPAK_CONF_OPTS += -Dsystemd=disabled
FLATPAK_CONF_OPTS += -Dtests=false

# the bundled bubblewrap/dbus-proxy are git wraps that can't be fetched here
FLATPAK_CONF_OPTS += -Dsystem_bubblewrap=/usr/bin/bwrap
FLATPAK_CONF_OPTS += -Dsystem_dbus_proxy=/usr/bin/xdg-dbus-proxy

# polkit's ITS rules for the .policy translations are only in staging
FLATPAK_NINJA_ENV += GETTEXTDATADIRS=$(STAGING_DIR)/usr/share/gettext

ifeq ($(BR2_PACKAGE_XLIB_LIBXAU),y)
FLATPAK_CONF_OPTS += -Dxauth=enabled
FLATPAK_DEPENDENCIES += xlib_libXau
else
FLATPAK_CONF_OPTS += -Dxauth=disabled
endif

ifeq ($(BR2_PACKAGE_ZSTD),y)
FLATPAK_CONF_OPTS += -Dlibzstd=enabled
FLATPAK_DEPENDENCIES += zstd
else
FLATPAK_CONF_OPTS += -Dlibzstd=disabled
endif

ifeq ($(BR2_PACKAGE_WAYLAND)$(BR2_PACKAGE_WAYLAND_PROTOCOLS),yy)
FLATPAK_CONF_OPTS += -Dwayland_security_context=enabled
FLATPAK_DEPENDENCIES += wayland wayland-protocols
else
FLATPAK_CONF_OPTS += -Dwayland_security_context=disabled
endif

define FLATPAK_INSTALL_SCRIPTS
	$(INSTALL) -D -m 0755 $(FLATPAK_PKGDIR)/batocera-flatpak-update $(TARGET_DIR)/usr/bin/batocera-flatpak-update
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/hooks
	ln -sf /usr/bin/batocera-flatpak-update $(TARGET_DIR)/usr/share/emulationstation/hooks/preupdate-gamelists-flatpak
	ln -sf /usr/bin/batocera-steam-update   $(TARGET_DIR)/usr/share/emulationstation/hooks/preupdate-gamelists-steam
endef

FLATPAK_POST_INSTALL_TARGET_HOOKS += FLATPAK_INSTALL_SCRIPTS

$(eval $(meson-package))
$(eval $(host-meson-package))
$(eval $(emulator-info-package))
