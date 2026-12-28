################################################################################
#
# moonlight-common
#
################################################################################
# Version: Commits on Feb 06, 2026
MOONLIGHT_COMMON_VERSION = 1.0.0
MOONLIGHT_COMMON_SOURCE =
MOONLIGHT_COMMON_LICENSE = LGPL-3.0+
MOONLIGHT_COMMON_EMULATOR_INFO = moonlight.emulator.yml

$(eval $(generic-package))
$(eval $(emulator-info-package))
