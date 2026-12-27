################################################################################
#
# doomretro
#
################################################################################
# Version: Commits on Dec 27, 2026
DOOMRETRO_VERSION = 3827deafcca68e0ce1ab7e29f5b032cb3365f0d5
DOOMRETRO_SITE = $(call github,bradharding,doomretro,$(DOOMRETRO_VERSION))
DOOMRETRO_LICENSE = GPL-3.0+
DOOMRETRO_DEPENDENCIES = sdl2 sdl2_mixer
DOOMRETRO_DEPENDENCIES += host-pkgconf
DOOMRETRO_EMULATOR_INFO = doomretro.emulator.yml

DOOMRETRO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
