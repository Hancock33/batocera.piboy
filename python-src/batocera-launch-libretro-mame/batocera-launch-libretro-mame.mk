################################################################################
#
# batocera-launch-libretro-mame
#
################################################################################

BATOCERA_LAUNCH_LIBRETRO_MAME_SETUP_TYPE = hatch
BATOCERA_LAUNCH_LIBRETRO_MAME_DEPENDENCIES += batocera-launch batocera-launch-libretro
BATOCERA_LAUNCH_LIBRETRO_MAME_DEPENDENCIES += batocera-launch-mame-common python-batocera-common

$(eval $(local-python-package))
