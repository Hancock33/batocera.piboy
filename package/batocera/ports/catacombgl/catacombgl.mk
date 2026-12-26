################################################################################
#
# catacombgl
#
################################################################################
# Version: Commits on Dec 25, 2026
CATACOMBGL_VERSION = 5f1f9ef10f65c12ad6f3c49c8c3728babdde66bd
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
