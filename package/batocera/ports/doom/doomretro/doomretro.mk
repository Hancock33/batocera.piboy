################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 31, 2026
DOOMRETRO_VERSION = 53e0cbc90f5a1d8599e224dc66384c3d9c9440f2
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-3.0+
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_mixer
DOOMRETRO_DEPENDENCIES += host-pkgconf
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
