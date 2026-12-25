################################################################################
#
# touchegg
#
################################################################################
# Version: Commits on May 24, 2025
TOUCHEGG_VERSION = 2.0.18
TOUCHEGG_SITE = $(call github,JoseExposito,touchegg,$(TOUCHEGG_VERSION))
TOUCHEGG_LICENSE = GPL-3.0+
TOUCHEGG_LICENSE_FILES = COPYING
TOUCHEGG_DEPENDENCIES = cairo libglib2 libinput pugixml xapp_xinput xlib_libX11
TOUCHEGG_DEPENDENCIES += xlib_libXi xlib_libXrandr xlib_libXtst

TOUCHEGG_CONF_OPTS += -DCMAKE_INSTALL_PREFIX=$(STAGING_DIR)/usr/
TOUCHEGG_CONF_OPTS += -DUSE_SYSTEMD=0

ifeq ($(BR2_PACKAGE_LIBGTK3),y)
TOUCHEGG_DEPENDENCIES += libgtk3
TOUCHEGG_CONF_OPTS += -DAUTO_COLORS=ON
else
TOUCHEGG_CONF_OPTS += -DAUTO_COLORS=OFF
endif

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
TOUCHEGG_DEPENDENCIES += udev
endif

define TOUCHEGG_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/touchegg $(TARGET_DIR)/usr/bin/touchegg
	$(INSTALL) -D -m 0644 $(TOUCHEGG_PKGDIR)/touchegg.conf $(TARGET_DIR)/usr/share/touchegg/touchegg.conf
	$(INSTALL) -d $(TARGET_DIR)/etc/xdg
	ln -sfn /usr/share/touchegg $(TARGET_DIR)/etc/xdg/touchegg
endef

$(eval $(cmake-package))
