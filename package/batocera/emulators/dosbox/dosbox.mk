################################################################################
#
# dosbox
#
################################################################################
# Version: Commits on Jan 11, 2020
DOSBOX_VERSION = e6b88ad03202d1f74e329f54f213d3b070bd6202
DOSBOX_SITE = $(call github,duganchen,dosbox,$(DOSBOX_VERSION))
DOSBOX_LICENSE = GPL-2.0
DOSBOX_DEPENDENCIES = alsa-lib fluidsynth libgl libglew libglu libpng sdl2 sdl2_net
DOSBOX_DEPENDENCIES += zlib
DOSBOX_EMULATOR_INFO = dosbox.emulator.yml

DOSBOX_AUTORECONF = YES

# clang rejects the register keyword in C++17
DOSBOX_CONF_ENV += CXXFLAGS="$(TARGET_CXXFLAGS) -Wno-register"

DOSBOX_CONF_OPTS += --enable-core-inline
DOSBOX_CONF_OPTS += --enable-dynrec
DOSBOX_CONF_OPTS += --enable-unaligned_memory
DOSBOX_CONF_OPTS += --with-sdl-prefix="$(STAGING_DIR)/usr"

$(eval $(autotools-package))
$(eval $(emulator-info-package))
