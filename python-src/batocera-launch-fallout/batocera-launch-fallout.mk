################################################################################
#
# batocera-launch-fallout
#
################################################################################

BATOCERA_LAUNCH_FALLOUT_SETUP_TYPE = hatch
BATOCERA_LAUNCH_FALLOUT_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
