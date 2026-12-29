################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 29, 2026
DOOMRETRO_VERSION = a7b856ef067ee2889e97d1be3b9f04b137cc0ca1
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-3.0+
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_mixer
DOOMRETRO_DEPENDENCIES += host-pkgconf
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
