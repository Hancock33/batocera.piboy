################################################################################
#
# batocera-launch-gaelco
#
################################################################################

BATOCERA_LAUNCH_GAELCO_SETUP_TYPE = hatch
BATOCERA_LAUNCH_GAELCO_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
