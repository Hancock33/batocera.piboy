################################################################################
#
# steamdeck-dsp
#
################################################################################
# Version: Commits on Dec 19, 2025
STEAMDECK_DSP_VERSION = 0.83-1
STEAMDECK_DSP_SOURCE =
STEAMDECK_DSP_LICENSE = LGPL-2.1+
STEAMDECK_DSP_DEPENDENCIES = alsa-ucm-conf pipewire sound-open-firmware wireplumber

define STEAMDECK_DSP_INSTALL_TARGET_CMDS
	rsync -a $(STEAMDECK_DSP_PKGDIR)/usr $(TARGET_DIR)/
	rsync -a $(STEAMDECK_DSP_PKGDIR)/lib $(TARGET_DIR)/
	# PipeWire and WirePlumber configs, which the init script only enables on Steam Decks
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/steamdeck-dsp $(STEAMDECK_DSP_PKGDIR)/*.conf
	$(INSTALL) -D -m 0755 $(STEAMDECK_DSP_PKGDIR)/S19steamdeck-audio $(TARGET_DIR)/etc/init.d/S19steamdeck-audio
endef

$(eval $(generic-package))
