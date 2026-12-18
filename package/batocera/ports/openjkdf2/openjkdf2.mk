################################################################################
# This file is part of the batocera distribution (https://batocera.org).
# Copyright (c) 2025+.
#
# This script is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, version 3.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <http://www.gnu.org/licenses/>.
#
# YOU MUST KEEP THIS HEADER AS IT IS
################################################################################
#
# openjkdf2
#
################################################################################
# Version: Commits on Dec 18, 2026
OPENJKDF2_VERSION = 1203be8b68b8a6db9bbe8776d28e1b22e784f0ea
OPENJKDF2_SITE = https://github.com/shinyquagsire23/OpenJKDF2.git
OPENJKDF2_SITE_METHOD = git
OPENJKDF2_GIT_SUBMODULES = YES
OPENJKDF2_LICENSE = GPL-2.0, MIT
OPENJKDF2_LICENSE_FILES = LICENSE.txt
OPENJKDF2_DEPENDENCIES += gamenetworkingsockets libcurl libfreeglut libglew libgtk3 libpng openal
OPENJKDF2_DEPENDENCIES += physfs protobuf python3 sdl3 sdl3_mixer zlib
OPENJKDF2_DEPENDENCIES += host-clang host-python-cog
OPENJKDF2_EMULATOR_INFO = openjkdf2.emulator.yml

OPENJKDF2_SUPPORTS_IN_SOURCE_BUILD = NO

OPENJKDF2_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
OPENJKDF2_CONF_OPTS += -DCMAKE_EXE_LINKER_FLAGS="-Wl,-O1,--as-needed -fuse-ld=mold -lm -lstdc++"
OPENJKDF2_CONF_OPTS += -DCMAKE_C_FLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include/SDL3 -I$(STAGING_DIR)/usr/include/SDL3_mixer"
OPENJKDF2_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -I$(STAGING_DIR)/usr/include/SDL3 -I$(STAGING_DIR)/usr/include/SDL3_mixer -I$(STAGING_DIR)/usr/include/GameNetworkingSockets"
OPENJKDF2_CONF_OPTS += -DCMAKE_INSTALL_PREFIX="/usr/bin"
OPENJKDF2_CONF_OPTS += -DPLAT_LINUX_64=ON
# Avoid building libraries set crosscompiling off, although we are...
OPENJKDF2_CONF_OPTS += -DCMAKE_CROSSCOMPILING=NO

define OPENJKDF2_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/openjkdf2 $(TARGET_DIR)/usr/bin/openjkdf2
endef

define OPENJKDF2_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(OPENJKDF2_PKGDIR)/openjkdf2.keys
endef

OPENJKDF2_POST_INSTALL_TARGET_HOOKS += OPENJKDF2_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
