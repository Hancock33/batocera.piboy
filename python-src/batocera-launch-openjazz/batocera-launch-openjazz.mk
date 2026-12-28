################################################################################
#
# batocera-launch-openjazz
#
################################################################################

BATOCERA_LAUNCH_OPENJAZZ_SETUP_TYPE = hatch
BATOCERA_LAUNCH_OPENJAZZ_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
