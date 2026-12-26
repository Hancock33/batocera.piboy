################################################################################
#
# taradino
#
################################################################################
# Version: Commits on Dec 26, 2026
TARADINO_VERSION = 297f4b26bbe7cbc905980496a0e3deab620aab7c
TARADINO_SITE = $(call github,fabiangreffrath,taradino,$(TARADINO_VERSION))
TARADINO_LICENSE = GPL-2.0
TARADINO_LICENSE_FILES = README.md
TARADINO_DEPENDENCIES = fluidsynth libsndfile sdl3
TARADINO_DEPENDENCIES += host-pkgconf
TARADINO_EMULATOR_INFO = taradino.emulator.yml

TARADINO_SUPPORTS_IN_SOURCE_BUILD = NO

$(eval $(cmake-package))
$(eval $(emulator-info-package))
