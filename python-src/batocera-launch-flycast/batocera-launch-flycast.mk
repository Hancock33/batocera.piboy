################################################################################
#
# batocera-launch-flycast
#
################################################################################

BATOCERA_LAUNCH_FLYCAST_SETUP_TYPE = hatch
BATOCERA_LAUNCH_FLYCAST_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
