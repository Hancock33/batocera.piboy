################################################################################
#
# batocera-launch-openjkdf2
#
################################################################################

BATOCERA_LAUNCH_OPENJKDF2_SETUP_TYPE = hatch
BATOCERA_LAUNCH_OPENJKDF2_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
