################################################################################
#
# batocera-launch-arcadeduck
#
################################################################################

BATOCERA_LAUNCH_ARCADEDUCK_SETUP_TYPE = hatch
BATOCERA_LAUNCH_ARCADEDUCK_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
