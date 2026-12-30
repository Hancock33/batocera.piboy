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
# ymir
#
################################################################################
# Version: Commits on Dec 14, 2026
YMIR_VERSION = v0.4.3
YMIR_SITE = https://github.com/ymir-emu/Ymir
YMIR_SITE_METHOD = git
YMIR_GIT_SUBMODULES = YES
YMIR_LICENSE = GPL-3.0
YMIR_LICENSE_FILES = LICENSE
YMIR_DEPENDENCIES += cereal cxxopts date fmt json-for-modern-cpp libcurl lz4
YMIR_DEPENDENCIES += miniz nghttp2 openssl rtmidi
YMIR_DEPENDENCIES += sdl3 semver tomlplusplus xxhash zlib zstd
YMIR_DEPENDENCIES += host-pkgconf
YMIR_EMULATOR_INFO = ymir.emulator.yml

YMIR_SUPPORTS_IN_SOURCE_BUILD = NO

YMIR_CONF_OPTS += -DYmir_DEV_BUILD=OFF
YMIR_CONF_OPTS += -DYmir_ENABLE_DEVLOG=OFF
YMIR_CONF_OPTS += -DYmir_ENABLE_IMGUI_DEMO=OFF
YMIR_CONF_OPTS += -DYmir_ENABLE_IPO=ON
YMIR_CONF_OPTS += -DYmir_ENABLE_SANDBOX=OFF
YMIR_CONF_OPTS += -DYmir_ENABLE_TESTS=OFF
YMIR_CONF_OPTS += -DYmir_ENABLE_UPDATE_CHECKS=OFF
YMIR_CONF_OPTS += -DYmir_ENABLE_YMDASM=OFF

YMIR_CONF_OPTS += -DCMAKE_DISABLE_FIND_PACKAGE_Vulkan=ON

# No C++ modules here. With clang the scan for them skips our compiler wrapper
# and then rejects the precompiled header, as its PIE setting differs.
YMIR_CONF_OPTS += -DCMAKE_CXX_SCAN_FOR_MODULES=OFF

ifeq ($(BR2_X86_CPU_HAS_AVX2),y)
YMIR_CONF_OPTS += -DYmir_AVX2=ON
endif

define YMIR_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/apps/ymir-sdl3/ymir-sdl3 $(TARGET_DIR)/usr/bin/ymir
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
