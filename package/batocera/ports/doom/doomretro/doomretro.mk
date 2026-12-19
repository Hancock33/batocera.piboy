################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 19, 2026
DOOMRETRO_VERSION = a91e38bbc6af5a70c9aa05e592f2da303f7d9b54
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-2.0
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_image sdl2_mixer
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
