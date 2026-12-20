################################################################################
#
# xbased
#
################################################################################
# Version: Commits on Dec 18, 2026
XBASED_VERSION = v1.3.10
XBASED_SITE = $(call github,crazyriddler,xbased,$(XBASED_VERSION))
XBASED_LICENSE = GPL-3.0+
XBASED_LICENSE_FILES = COPYING LICENSE
XBASED_EMULATOR_INFO = xbased.emulator.yml
XBASED_SUBDIR = native
XBASED_SUPPORTS_IN_SOURCE_BUILD = NO
XBASED_CMAKE_BACKEND = ninja

XBASED_DEPENDENCIES = glslang libchdr nv2a-vsh-cpu sdl3 slirp spirv-reflect vulkan-headers
XBASED_DEPENDENCIES += vulkan-loader vulkan-sdk xxhash zlib zydis
XBASED_DEPENDENCIES += host-clang host-lld

XBASED_CONF_OPTS += -DCMAKE_BUILD_TYPE=Release
XBASED_CONF_OPTS += -DCMAKE_CXX_COMPILER=$(HOST_DIR)/bin/clang++
XBASED_CONF_OPTS += -DCMAKE_C_COMPILER=$(HOST_DIR)/bin/clang
XBASED_CONF_OPTS += -DCMAKE_EXE_LINKER_FLAGS="-fuse-ld=lld -lstdc++"
XBASED_CONF_OPTS += -DXBASED_SYSTEM_LIBS=ON

define XBASED_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/xbased
	$(INSTALL) -m 0755 $(@D)/native/buildroot-build/xbased $(TARGET_DIR)/usr/bin/xbased/
	cp -pr $(addprefix $(@D)/native/buildroot-build/,cheats fonts mods shaders) $(TARGET_DIR)/usr/bin/xbased/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
