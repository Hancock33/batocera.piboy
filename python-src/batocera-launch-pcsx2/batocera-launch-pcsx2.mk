################################################################################
#
# batocera-launch-pcsx2
#
################################################################################

BATOCERA_LAUNCH_PCSX2_SETUP_TYPE = hatch
BATOCERA_LAUNCH_PCSX2_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
