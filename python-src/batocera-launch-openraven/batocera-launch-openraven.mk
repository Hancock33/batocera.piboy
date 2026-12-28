################################################################################
#
# batocera-launch-openraven
#
################################################################################

BATOCERA_LAUNCH_OPENRAVEN_SETUP_TYPE = hatch
BATOCERA_LAUNCH_OPENRAVEN_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
