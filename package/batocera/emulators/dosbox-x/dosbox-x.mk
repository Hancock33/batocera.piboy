################################################################################
#
# dosbox-x
#
################################################################################
# Version: Commits on Dec 01, 2026
DOSBOX_X_VERSION = dosbox-x-v2026.12.01-osfree
DOSBOX_X_SITE = $(call github,joncampbell123,dosbox-x,$(DOSBOX_X_VERSION))
DOSBOX_X_LICENSE = GPL-2.0
DOSBOX_X_DEPENDENCIES = alsa-lib fluidsynth freetype libpcap libpng linux-headers sdl2
DOSBOX_X_DEPENDENCIES += sdl2_net slirp zlib
DOSBOX_X_DEPENDENCIES += host-pkgconf
DOSBOX_X_EMULATOR_INFO = dosbox-x.emulator.yml

DOSBOX_X_AUTORECONF = YES

DOSBOX_X_CONF_OPTS += --disable-avcodec
DOSBOX_X_CONF_OPTS += --enable-dynrec
DOSBOX_X_CONF_OPTS += --enable-sdl2
DOSBOX_X_CONF_OPTS += --enable-unaligned_memory
DOSBOX_X_CONF_OPTS += --with-sdl2-prefix="$(STAGING_DIR)/usr"

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
DOSBOX_X_DEPENDENCIES += libgl
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
DOSBOX_X_DEPENDENCIES += xlib_libX11 xlib_libXrandr xlib_libxkbfile
endif

define DOSBOX_X_CONFIGURE_CONFIG
	$(INSTALL) -D -m 0644 $(@D)/dosbox-x.reference.conf $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/dosbox/dosboxx.conf
endef

DOSBOX_X_POST_INSTALL_TARGET_HOOKS += DOSBOX_X_CONFIGURE_CONFIG

$(eval $(autotools-package))
$(eval $(emulator-info-package))
