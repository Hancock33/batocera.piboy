################################################################################
#
# batocera-retroachievements-sounds
#
################################################################################
# Version: Commits on Dec 16, 2026

define BATOCERA_RETROACHIEVEMENTS_SOUNDS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/libretro/assets/sounds $(BATOCERA_RETROACHIEVEMENTS_SOUNDS_PKGDIR)/sounds/*.ogg
endef

$(eval $(generic-package))
