################################################################################
#
# grim
#
################################################################################
# Version: Commits on Jul 06, 2025
GRIM_VERSION = 1.5.0
GRIM_SITE = https://gitlab.freedesktop.org/emersion/grim/-/releases/v$(GRIM_VERSION)/downloads
GRIM_LICENSE = MIT
GRIM_LICENSE_FILES = LICENSE
GRIM_DEPENDENCIES = libpng pixman

ifeq ($(BR2_PACKAGE_WAYLAND),y)
GRIM_DEPENDENCIES += wayland wayland-protocols
endif

GRIM_CONF_OPTS += -Dman-pages=disabled
GRIM_CONF_OPTS += -Dwerror=false

ifeq ($(BR2_riscv),y)
GRIM_CONF_OPTS += -Djpeg=disabled
endif

$(eval $(meson-package))
