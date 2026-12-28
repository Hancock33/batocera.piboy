################################################################################
#
# ikemen
#
################################################################################
# Version: Commits on Sept 11, 2026
IKEMEN_VERSION = v1.0.0
IKEMEN_SITE = $(call github,ikemen-engine,Ikemen-GO,$(IKEMEN_VERSION))
IKEMEN_LICENSE = MIT
IKEMEN_LICENSE_FILES = LICENCE.txt
IKEMEN_DEPENDENCIES = ffmpeg libgtk3 libxmp mesa3d sdl2 xlib_libX11
IKEMEN_DEPENDENCIES += host-pkgconf
IKEMEN_EMULATOR_INFO = ikemen.emulator.yml

IKEMEN_BUILD_TARGETS = src
IKEMEN_BIN_NAME = ikemen
IKEMEN_GO_ENV = GOEXPERIMENT=arenas
IKEMEN_LDFLAGS = -X main.Version=$(IKEMEN_VERSION)

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
IKEMEN_DEPENDENCIES += libgl
endif

$(eval $(golang-package))
$(eval $(emulator-info-package))
