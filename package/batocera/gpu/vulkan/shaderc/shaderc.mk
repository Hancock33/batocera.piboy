################################################################################
#
# shaderc
#
################################################################################
# Version: Commits on Dec 03, 2026
SHADERC_VERSION = v2026.5
SHADERC_SITE = $(call github,google,shaderc,$(SHADERC_VERSION))
SHADERC_LICENSE = Apache-2.0
SHADERC_LICENSE_FILES = LICENSE
SHADERC_DEPENDENCIES = glslang spirv-tools vulkan-headers vulkan-loader

SHADERC_INSTALL_STAGING = YES
SHADERC_SUPPORTS_IN_SOURCE_BUILD = NO

SHADERC_CONF_OPTS += -DSHADERC_SKIP_COPYRIGHT_CHECK=ON
SHADERC_CONF_OPTS += -DSHADERC_SKIP_EXAMPLES=ON
SHADERC_CONF_OPTS += -DSHADERC_SKIP_TESTS=ON
SHADERC_CONF_OPTS += -Dglslang_SOURCE_DIR=$(STAGING_DIR)/usr/include/glslang

# Host variant: provides glslc on the build host, for packages that compile
# GLSL to SPIR-V at build time (e.g. keisho).
HOST_SHADERC_DEPENDENCIES = host-glslang host-spirv-headers host-spirv-tools
HOST_SHADERC_CONF_OPTS += -DSHADERC_SKIP_COPYRIGHT_CHECK=ON
HOST_SHADERC_CONF_OPTS += -DSHADERC_SKIP_EXAMPLES=ON
HOST_SHADERC_CONF_OPTS += -DSHADERC_SKIP_TESTS=ON
HOST_SHADERC_CONF_OPTS += -Dglslang_SOURCE_DIR=$(HOST_DIR)/include/glslang

define SHADERC_THIRDPARTY
	$(SED) '/third_party/d' -i $(@D)/CMakeLists.txt
	$(SED) '/build-version/d' -i $(@D)/glslc/CMakeLists.txt
endef

# The version script reads the CHANGES file of spirv-tools, so this has to
# run once the dependencies are there, with the matching target or host tree
define SHADERC_BUILD_VERSION
	$(@D)/utils/update_build_version.py $(@D) $(SPIRV_TOOLS_DIR) $(GLSLANG_DIR) $(@D)/glslc/src/build-version.inc
endef

define HOST_SHADERC_BUILD_VERSION
	$(@D)/utils/update_build_version.py $(@D) $(HOST_SPIRV_TOOLS_DIR) $(HOST_GLSLANG_DIR) $(@D)/glslc/src/build-version.inc
endef

SHADERC_PRE_CONFIGURE_HOOKS += SHADERC_THIRDPARTY SHADERC_BUILD_VERSION
HOST_SHADERC_PRE_CONFIGURE_HOOKS += SHADERC_THIRDPARTY HOST_SHADERC_BUILD_VERSION

$(eval $(cmake-package))
$(eval $(host-cmake-package))
