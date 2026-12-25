################################################################################
#
# batocera-launch-mupen64plus
#
################################################################################

BATOCERA_LAUNCH_MUPEN64PLUS_SETUP_TYPE = hatch
BATOCERA_LAUNCH_MUPEN64PLUS_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
