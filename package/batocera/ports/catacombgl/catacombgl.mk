################################################################################
#
# catacombgl
#
################################################################################
# Version: Commits on Dec 20, 2026
CATACOMBGL_VERSION = 662cebae575a5063682ffce65367b585d919e07e
CATACOMBGL_SITE = $(call github,ArnoAnsems,CatacombGL,$(CATACOMBGL_VERSION))
CATACOMBGL_LICENSE = GPL-3.0
CATACOMBGL_LICENSE_FILES = LICENSE
CATACOMBGL_DEPENDENCIES = sdl3
CATACOMBGL_EMULATOR_INFO = catacombgl.emulator.yml

CATACOMBGL_SUPPORTS_IN_SOURCE_BUILD = NO

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
CATACOMBGL_DEPENDENCIES += libgl
endif

define CATACOMBGL_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(CATACOMBGL_PKGDIR)/catacomb.keys
endef

CATACOMBGL_POST_INSTALL_TARGET_HOOKS = CATACOMBGL_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
