################################################################################
#
# batocera-launch-openjk
#
################################################################################

BATOCERA_LAUNCH_OPENJK_SETUP_TYPE = hatch
BATOCERA_LAUNCH_OPENJK_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
