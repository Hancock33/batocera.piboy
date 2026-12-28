################################################################################
#
# batocera-launch-openmohaa
#
################################################################################

BATOCERA_LAUNCH_OPENMOHAA_SETUP_TYPE = hatch
BATOCERA_LAUNCH_OPENMOHAA_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
