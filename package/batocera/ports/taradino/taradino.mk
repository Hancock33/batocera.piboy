################################################################################
#
# taradino
#
################################################################################
# Version: Commits on Dec 20, 2026
TARADINO_VERSION = 8611963ebd866cd6cc412763b9b18df26d41c20d
TARADINO_SITE = $(call github,fabiangreffrath,taradino,$(TARADINO_VERSION))
TARADINO_LICENSE = GPL-2.0
TARADINO_LICENSE_FILES = README.md
TARADINO_DEPENDENCIES = fluidsynth libsndfile sdl3
TARADINO_EMULATOR_INFO = taradino.emulator.yml

TARADINO_SUPPORTS_IN_SOURCE_BUILD = NO

TARADINO_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

define TARADINO_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(TARADINO_PKGDIR)/rott.keys
endef
TARADINO_POST_INSTALL_TARGET_HOOKS += TARADINO_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
