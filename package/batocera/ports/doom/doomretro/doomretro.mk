################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 22, 2026
DOOMRETRO_VERSION = c2a369ce39bbf2774f9be2accd9a5e87aa87eb65
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-2.0
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_image sdl2_mixer
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
