################################################################################
#
# glslang
#
################################################################################
# Version: Commits on Dec 01, 2026
GLSLANG_VERSION = vulkan-sdk-1.4.370.0
GLSLANG_SITE = $(call github,KhronosGroup,glslang,$(GLSLANG_VERSION))
GLSLANG_LICENSE = BSD-3-Clause, BSD-2-Clause, MIT, Apache-2.0, GPL-3.0+ with Bison exception
GLSLANG_LICENSE_FILES = LICENSE.txt
GLSLANG_DEPENDENCIES = spirv-tools vulkan-headers vulkan-loader

GLSLANG_INSTALL_STAGING = YES
GLSLANG_SUPPORTS_IN_SOURCE_BUILD = NO

GLSLANG_CONF_OPTS += -DALLOW_EXTERNAL_SPIRV_TOOLS=1
GLSLANG_CONF_OPTS += -DBUILD_EXTERNAL=OFF
GLSLANG_CONF_OPTS += -DENABLE_GLSLANG_BINARIES=OFF
GLSLANG_CONF_OPTS += -DENABLE_PCH=OFF
GLSLANG_CONF_OPTS += -DGLSLANG_TESTS=OFF
GLSLANG_CONF_OPTS += -DSPIRV-Tools-opt_DIR=$(STAGING_DIR)/usr/lib/cmake/SPIRV-Tools-opt
GLSLANG_CONF_OPTS += -DSPIRV-Tools_DIR=$(STAGING_DIR)/usr/lib/cmake/SPIRV-Tools

HOST_GLSLANG_DEPENDENCIES = host-spirv-tools

HOST_GLSLANG_CONF_OPTS += -DALLOW_EXTERNAL_SPIRV_TOOLS=1
HOST_GLSLANG_CONF_OPTS += -DENABLE_OPT=1
HOST_GLSLANG_CONF_OPTS += -DENABLE_PCH=OFF
HOST_GLSLANG_CONF_OPTS += -DGLSLANG_TESTS=OFF
HOST_GLSLANG_CONF_OPTS += -DSPIRV-Tools-opt_DIR=$(HOST_DIR)/lib/cmake/SPIRV-Tools-opt
HOST_GLSLANG_CONF_OPTS += -DSPIRV-Tools_DIR=$(HOST_DIR)/lib/cmake/SPIRV-Tools

ifeq ($(BR2_PACKAGE_MESA3D),y)
GLSLANG_DEPENDENCIES += mesa3d
endif

# host-shaderc uses the build directory of the host package
HOST_GLSLANG_SDK_STAMPS = NO

$(eval $(cmake-package))
$(eval $(host-cmake-package))
