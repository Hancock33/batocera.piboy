################################################################################
#
# faudio
#
################################################################################
# Version: Commits on Dec 01, 2026
FAUDIO_VERSION = 26.12
FAUDIO_SITE = $(call github,FNA-XNA,FAudio,$(FAUDIO_VERSION))
FAUDIO_LICENSE = Zlib
FAUDIO_LICENSE_FILES = LICENSE
FAUDIO_DEPENDENCIES = sdl3
FAUDIO_DEPENDENCIES += host-bison host-flex host-libtool

FAUDIO_SUPPORTS_IN_SOURCE_BUILD = NO
FAUDIO_INSTALL_STAGING = YES

ifeq ($(BR2_PACKAGE_WINE_CUSTOM),y)
FAUDIO_DEPENDENCIES += host-wine-custom
endif

FAUDIO_CONF_OPTS += -DGSTREAMER=ON

ifeq ($(BR2_i386),y)
FAUDIO_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
endif

$(eval $(cmake-package))
