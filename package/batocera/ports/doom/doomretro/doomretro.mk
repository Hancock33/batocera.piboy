################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 15, 2026
DOOMRETRO_VERSION = 643fc5d3adf76565dd8ece430d2af37d06d90da4
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-2.0
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_image sdl2_mixer
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
