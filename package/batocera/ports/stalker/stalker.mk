################################################################################
#
# stalker
#
################################################################################
# Version: Commits on Dec 19, 2026
STALKER_VERSION = 6ed63c076168a0763c57822ff9ed9982554be636
STALKER_BRANCH = dev
STALKER_SITE = https://github.com/OpenXRay/xray-16.git
STALKER_SITE_METHOD = git
STALKER_GIT_SUBMODULES = YES
STALKER_LICENSE = GPL-2.0
STALKER_DEPENDENCIES = sdl2 sdl2_mixer
STALKER_EMULATOR_INFO = stalker.emulator.yml

STALKER_SUPPORTS_IN_SOURCE_BUILD = NO

STALKER_CONF_OPTS += -DCMAKE_CXX_COMPILER=$(TARGET_CXX)
STALKER_CONF_OPTS += -DCMAKE_C_COMPILER=$(TARGET_CC)
STALKER_CONF_OPTS += -DUSE_LTO=ON

$(eval $(cmake-package))
$(eval $(emulator-info-package))
