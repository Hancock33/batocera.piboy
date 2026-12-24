################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 24, 2026
DOOMRETRO_VERSION = e629d07d421c5f608811183ef4e33f00fc76ac5c
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-3.0+
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_mixer
DOOMRETRO_DEPENDENCIES += host-pkgconf
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
