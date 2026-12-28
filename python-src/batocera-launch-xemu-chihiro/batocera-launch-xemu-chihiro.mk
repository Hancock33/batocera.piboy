################################################################################
#
# batocera-launch-xemu-chihiro
#
################################################################################

BATOCERA_LAUNCH_XEMU_CHIHIRO_SETUP_TYPE = hatch
BATOCERA_LAUNCH_XEMU_CHIHIRO_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
