################################################################################
#
# batocera-launch-linuxloader
#
################################################################################

BATOCERA_LAUNCH_LINUXLOADER_SETUP_TYPE = hatch
BATOCERA_LAUNCH_LINUXLOADER_DEPENDENCIES += batocera-launch python-batocera-common

$(eval $(local-python-package))
