################################################################################
#
# freedroid
#
################################################################################
# Version: Commits on Nov 14, 2026
FREEDROID_VERSION = d031e4ed4c8a7d50c8d86ef07a1c303811c902f1
FREEDROID_SITE = $(call github,ReinhardPrix,FreedroidClassic,$(FREEDROID_VERSION))
FREEDROID_LICENSE = GPL-2.0
FREEDROID_DEPENDENCIES = jpeg libpng libxmp sdl3 sdl3_image sdl3_mixer zlib
FREEDROID_DEPENDENCIES += host-pkgconf
FREEDROID_EMULATOR_INFO = freedroid.emulator.yml

FREEDROID_AUTORECONF = YES

define FREEDROID_INSTALL_TARGET_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D) PREFIX=/usr STRIP=/bin/true DESTDIR=$(TARGET_DIR) install
	# install es media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/freedroid
	cp -a  $(FREEDROID_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/freedroid/
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(FREEDROID_PKGDIR)/freedroid.keys
endef

$(eval $(autotools-package))
$(eval $(emulator-info-package))
