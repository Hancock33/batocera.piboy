################################################################################
#
# batocera-launch-mame
#
################################################################################

BATOCERA_LAUNCH_MAME_SETUP_TYPE = hatch
BATOCERA_LAUNCH_MAME_DEPENDENCIES += batocera-launch batocera-launch-mame-common python-batocera-common

$(eval $(local-python-package))
