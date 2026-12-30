################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 30, 2026
DOOMRETRO_VERSION = 7c9ddb080d3354639a78f3728eb0147e05d27101
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-3.0+
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_mixer
DOOMRETRO_DEPENDENCIES += host-pkgconf
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
