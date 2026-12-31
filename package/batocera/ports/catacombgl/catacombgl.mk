################################################################################
#
# catacombgl
#
################################################################################
# Version: Commits on Dec 31, 2026
CATACOMBGL_VERSION = 684f0dc78daff810bdc064a4240643c84e55b446
CATACOMBGL_SITE = $(call github,ArnoAnsems,CatacombGL,$(CATACOMBGL_VERSION))
CATACOMBGL_LICENSE = GPL-3.0
CATACOMBGL_LICENSE_FILES = LICENSE
CATACOMBGL_DEPENDENCIES = sdl3
CATACOMBGL_EMULATOR_INFO = catacombgl.emulator.yml

CATACOMBGL_SUPPORTS_IN_SOURCE_BUILD = NO

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
CATACOMBGL_DEPENDENCIES += libgl
endif

$(eval $(cmake-package))
$(eval $(emulator-info-package))
