################################################################################
#
# catacombgl
#
################################################################################
# Version: Commits on Dec 19, 2026
CATACOMBGL_VERSION = dab275f61b36c83850c013715fc1cc07f936de3c
CATACOMBGL_SITE = $(call github,ArnoAnsems,CatacombGL,$(CATACOMBGL_VERSION))
CATACOMBGL_LICENSE = GPL-3.0
CATACOMBGL_LICENSE_FILES = COPYING.txt
CATACOMBGL_DEPENDENCIES = sdl3
CATACOMBGL_EMULATOR_INFO = catacombgl.emulator.yml

CATACOMBGL_SUPPORTS_IN_SOURCE_BUILD = NO

define CATACOMBGL_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(CATACOMBGL_PKGDIR)/catacomb.keys
endef

CATACOMBGL_POST_INSTALL_TARGET_HOOKS = CATACOMBGL_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
