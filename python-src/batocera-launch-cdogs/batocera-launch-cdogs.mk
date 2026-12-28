################################################################################
#
# batocera-launch-cdogs
#
################################################################################

BATOCERA_LAUNCH_CDOGS_SETUP_TYPE = hatch
BATOCERA_LAUNCH_CDOGS_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
