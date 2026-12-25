################################################################################
#
# batocera-launch-cgenius
#
################################################################################

BATOCERA_LAUNCH_CGENIUS_SETUP_TYPE = hatch
BATOCERA_LAUNCH_CGENIUS_DEPENDENCIES += batocera-launch python-batocera-common python-configobj

$(eval $(local-python-package))
