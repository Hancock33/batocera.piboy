################################################################################
#
# vulkan-utility-libraries
#
################################################################################
# Version: Commits on Dec 05, 2026
VULKAN_UTILITY_LIBRARIES_VERSION = vulkan-sdk-1.4.370.0
VULKAN_UTILITY_LIBRARIES_SITE = https://github.com/KhronosGroup/Vulkan-Utility-Libraries.git
VULKAN_UTILITY_LIBRARIES_SITE_METHOD = git
VULKAN_UTILITY_LIBRARIES_LICENSE = Apache-2.0
VULKAN_UTILITY_LIBRARIES_LICENSE_FILES = LICENSE.md
VULKAN_UTILITY_LIBRARIES_DEPENDENCIES = spirv-headers vulkan-headers

VULKAN_UTILITY_LIBRARIES_INSTALL_STAGING = YES
VULKAN_UTILITY_LIBRARIES_INSTALL_TARGET = NO

VULKAN_UTILITY_LIBRARIES_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

$(eval $(cmake-package))
