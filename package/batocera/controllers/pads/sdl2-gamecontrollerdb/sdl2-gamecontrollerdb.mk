################################################################################
#
# sdl2-gamecontrollerdb
#
################################################################################
# Version: Commits on Dec 26, 2026
SDL2_GAMECONTROLLERDB_VERSION = 70f82c2cf9390c3f0add552eb36b60d360c4f91d
SDL2_GAMECONTROLLERDB_SITE = $(call github,mdqinc,SDL_GameControllerDB,$(SDL2_GAMECONTROLLERDB_VERSION))
SDL2_GAMECONTROLLERDB_LICENSE = Zlib
SDL2_GAMECONTROLLERDB_LICENSE_FILES = LICENSE
SDL2_GAMECONTROLLERDB_DEPENDENCIES = sdl2
SDL2_GAMECONTROLLERDB_INSTALL_STAGING = YES

# xenia-edge builds this into its binary
define SDL2_GAMECONTROLLERDB_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 $(@D)/gamecontrollerdb.txt $(STAGING_DIR)/usr/share/sdlcontrollerdb/gamecontrollerdb.txt
endef

define SDL2_GAMECONTROLLERDB_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/gamecontrollerdb.txt $(TARGET_DIR)/usr/share/sdlcontrollerdb/gamecontrollerdb.txt
	$(INSTALL) -D -m 0755 $(SDL2_GAMECONTROLLERDB_PKGDIR)/S98sdlctl_db $(TARGET_DIR)/etc/init.d/S98sdlctl_db
endef

$(eval $(generic-package))
