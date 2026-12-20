################################################################################
#
# stenzek-shaderc
#
################################################################################
# Version: Commits on Dec 09, 2026
STENZEK_SHADERC_VERSION = 0465ccb0128d8493dffb566fa8e30b3754b31ab4
STENZEK_SHADERC_SITE = $(call github,stenzek,shaderc,$(STENZEK_SHADERC_VERSION))
STENZEK_SHADERC_LICENSE = Apache-2.0
STENZEK_SHADERC_LICENSE_FILES = LICENSE
STENZEK_SHADERC_DEPENDENCIES = glslang spirv-tools vulkan-headers vulkan-loader

STENZEK_SHADERC_INSTALL_STAGING = YES
STENZEK_SHADERC_SUPPORTS_IN_SOURCE_BUILD = NO

STENZEK_SHADERC_CONF_OPTS += -DSHADERC_ENABLE_HLSL=OFF
STENZEK_SHADERC_CONF_OPTS += -DSHADERC_SKIP_COPYRIGHT_CHECK=ON
STENZEK_SHADERC_CONF_OPTS += -DSHADERC_SKIP_EXAMPLES=ON
STENZEK_SHADERC_CONF_OPTS += -DSHADERC_SKIP_TESTS=ON
STENZEK_SHADERC_CONF_OPTS += -Dglslang_SOURCE_DIR=$(STAGING_DIR)/usr/include/glslang
STENZEK_SHADERC_INSTALL_STAGING_OPTS = --prefix /stenzek-shaderc

define STENZEK_SHADERC_THIRDPARTY
	$(SED) '/third_party/d' -i $(@D)/CMakeLists.txt
endef

STENZEK_SHADERC_PRE_CONFIGURE_HOOKS += STENZEK_SHADERC_THIRDPARTY

define STENZEK_SHADERC_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/lib/stenzek-shaderc
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/libshaderc/libshaderc_ds.* $(TARGET_DIR)/usr/lib/stenzek-shaderc/libshaderc_ds.so
	ln -sf /usr/lib/libsqlite3.so $(TARGET_DIR)/usr/lib/stenzek-shaderc/libsqlite3.so.3
endef

$(eval $(cmake-package))
