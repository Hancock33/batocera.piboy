################################################################################
#
# labwc
#
################################################################################
# Version: Commits on Oct 30, 2026
LABWC_VERSION = 0.20.3
LABWC_SITE = $(call github,labwc,labwc,$(LABWC_VERSION))
LABWC_LICENSE = GPL-2.0
LABWC_LICENSE_FILES = LICENSE
LABWC_DEPENDENCIES = cairo libglib2 libinput libpng libsfdo libxkbcommon libxml2 pango
LABWC_DEPENDENCIES += wayland wayland-protocols wlroots
LABWC_DEPENDENCIES += host-pkgconf

LABWC_CONF_OPTS += -Dman-pages=disabled
LABWC_CONF_OPTS += -Dstatic_analyzer=disabled
LABWC_CONF_OPTS += -Dtest=disabled

ifeq ($(BR2_PACKAGE_XORG7),y)
LABWC_DEPENDENCIES += libxcb
endif

ifeq ($(BR2_PACKAGE_XWAYLAND),y)
LABWC_CONF_OPTS += -Dxwayland=enabled
LABWC_DEPENDENCIES += xwayland
else
LABWC_CONF_OPTS += -Dxwayland=disabled
endif

ifeq ($(BR2_PACKAGE_LIBRSVG),y)
LABWC_CONF_OPTS += -Dsvg=enabled
LABWC_DEPENDENCIES += librsvg
else
LABWC_CONF_OPTS += -Dsvg=disabled
endif

$(eval $(meson-package))
