################################################################################
#
# hatari
#
################################################################################
# Version: Commits on Dec 29, 2026
HATARI_VERSION = 8f6d60f990e2fc55327204cd70fe691438f81f3a
HATARI_SITE = $(call github,hatari,hatari,$(HATARI_VERSION))
HATARI_LICENSE = GPL-3.0
HATARI_DEPENDENCIES = libarchive libcapsimage libpng libportmidi readline sdl2 zlib
HATARI_EMULATOR_INFO = hatari.emulator.yml

HATARI_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
HATARI_CONF_OPTS += -DENABLE_SDL3=OFF

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
HATARI_DEPENDENCIES += udev
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
HATARI_DEPENDENCIES += xlib_libX11
endif

define HATARI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/hatari $(TARGET_DIR)/usr/bin/hatari
	$(INSTALL) -d $(TARGET_DIR)/usr/share/hatari
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
