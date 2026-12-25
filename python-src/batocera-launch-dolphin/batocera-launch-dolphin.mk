################################################################################
#
# batocera-launch-dolphin
#
################################################################################

BATOCERA_LAUNCH_DOLPHIN_SETUP_TYPE = hatch
BATOCERA_LAUNCH_DOLPHIN_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
