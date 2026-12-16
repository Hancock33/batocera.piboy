################################################################################
#
# vulkan-validationlayers
#
################################################################################
# Version: Commits on Dec 11, 2026
VULKAN_VALIDATIONLAYERS_VERSION = vulkan-sdk-1.4.370.0
VULKAN_VALIDATIONLAYERS_SITE = https://github.com/KhronosGroup/Vulkan-ValidationLayers.git
VULKAN_VALIDATIONLAYERS_SITE_METHOD = git
VULKAN_VALIDATIONLAYERS_LICENSE = Apache-2.0
VULKAN_VALIDATIONLAYERS_LICENSE_FILES = LICENSE.txt
VULKAN_VALIDATIONLAYERS_DEPENDENCIES = spirv-headers spirv-tools vulkan-headers vulkan-utility-libraries

VULKAN_VALIDATIONLAYERS_INSTALL_STAGING = YES

ifeq ($(BR2_PACKAGE_WAYLAND),y)
VULKAN_VALIDATIONLAYERS_CONF_OPTS += -DBUILD_WSI_WAYLAND_SUPPORT=ON
else
VULKAN_VALIDATIONLAYERS_CONF_OPTS += -DBUILD_WSI_WAYLAND_SUPPORT=OFF
endif

$(eval $(cmake-package))
