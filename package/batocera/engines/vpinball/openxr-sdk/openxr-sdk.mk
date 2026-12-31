################################################################################
#
# openxr-sdk
#
################################################################################
# Version: Commits on Dec 27, 2026
OPENXR_SDK_VERSION = release-1.1.67
OPENXR_SDK_SITE = $(call github,KhronosGroup,OpenXR-SDK-Source,$(OPENXR_SDK_VERSION))
OPENXR_SDK_LICENSE = Apache-2.0
OPENXR_SDK_LICENSE_FILES = LICENSE
OPENXR_SDK_DEPENDENCIES = xlib_libX11
OPENXR_SDK_DEPENDENCIES += host-python-jinja2 host-python3

OPENXR_SDK_CMAKE_BACKEND = make
OPENXR_SDK_SUPPORTS_IN_SOURCE_BUILD = NO
OPENXR_SDK_INSTALL_STAGING = YES

OPENXR_SDK_CONF_OPTS += -DBUILD_WITH_SYSTEM_JSONCPP=OFF
OPENXR_SDK_CONF_OPTS += -DDYNAMIC_LOADER=ON
OPENXR_SDK_CONF_OPTS += -DPRESENTATION_BACKEND=xlib

$(eval $(cmake-package))
