################################################################################
#
# stalker
#
################################################################################
# Version: Commits on Dec 20, 2026
STALKER_VERSION = 2a8e51405682f9aae63c184a8174b6862ef8ef5d
STALKER_BRANCH = dev
STALKER_SITE = https://github.com/OpenXRay/xray-16.git
STALKER_SITE_METHOD = git
STALKER_GIT_SUBMODULES = YES
STALKER_LICENSE = GPL-2.0
STALKER_DEPENDENCIES = jpeg libogg libtheora libvorbis lzo openal sdl2
STALKER_EMULATOR_INFO = stalker.emulator.yml
STALKER_USE_GCC = YES

STALKER_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
