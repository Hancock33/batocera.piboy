################################################################################
#
# dosbox-x
#
################################################################################
# Version: Commits on Dec 01, 2026
DOSBOX_X_VERSION = dosbox-x-v2026.12.01-osfree
DOSBOX_X_SITE = $(call github,joncampbell123,dosbox-x,$(DOSBOX_X_VERSION))
DOSBOX_X_LICENSE = GPL-2.0
DOSBOX_X_DEPENDENCIES = fluidsynth libogg libpng libvorbis linux-headers sdl2 sdl2_net zlib
DOSBOX_X_EMULATOR_INFO = dosbox-x.emulator.yml

DOSBOX_X_AUTORECONF = YES

DOSBOX_X_CONF_OPTS += --disable-avcodec
DOSBOX_X_CONF_OPTS += --disable-sdl
DOSBOX_X_CONF_OPTS += --enable-core-inline
DOSBOX_X_CONF_OPTS += --enable-dynrec
DOSBOX_X_CONF_OPTS += --enable-sdl2
DOSBOX_X_CONF_OPTS += --enable-unaligned_memory
DOSBOX_X_CONF_OPTS += --with-sdl2-prefix="$(STAGING_DIR)/usr"

define DOSBOX_X_CONFIGURE_CONFIG
	$(INSTALL) -D -m 0644 $(@D)/dosbox-x.reference.conf $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/dosbox/dosboxx.conf
endef

DOSBOX_X_POST_INSTALL_TARGET_HOOKS += DOSBOX_X_CONFIGURE_CONFIG

$(eval $(autotools-package))
$(eval $(emulator-info-package))
