################################################################################
#
# batocera-launch-rpcs3
#
################################################################################

BATOCERA_LAUNCH_RPCS3_SETUP_TYPE = hatch
BATOCERA_LAUNCH_RPCS3_DEPENDENCIES += batocera-launch python-aiohttp python-batocera-common

$(eval $(local-python-package))
