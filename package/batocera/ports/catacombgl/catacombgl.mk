################################################################################
#
# catacombgl
#
################################################################################
# Version: Commits on Dec 14, 2026
CATACOMBGL_VERSION = 8b70ada0be3cca55d10ed1318df11ec827b24bd2
CATACOMBGL_SITE = $(call github,ArnoAnsems,CatacombGL,$(CATACOMBGL_VERSION))
CATACOMBGL_LICENSE = GPL-3.0
CATACOMBGL_LICENSE_FILES = COPYING.txt
CATACOMBGL_DEPENDENCIES = sdl3
CATACOMBGL_EMULATOR_INFO = catacombgl.emulator.yml

CATACOMBGL_SUPPORTS_IN_SOURCE_BUILD = NO

define CATACOMBGL_EVMAPY
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/evmapy $(CATACOMBGL_PKGDIR)/catacomb.keys
endef

CATACOMBGL_POST_INSTALL_TARGET_HOOKS = CATACOMBGL_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
