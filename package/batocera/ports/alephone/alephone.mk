################################################################################
#
# alephone
#
################################################################################
# Version: Commits on Nov 26, 2026
ALEPHONE_VERSION = 728bc217f1c74b26804a0a9e7d6fcd4f89628bad
ALEPHONE_SITE = $(call github,Aleph-One-Marathon,alephone,$(ALEPHONE_VERSION))
ALEPHONE_LICENSE = GPL-3.0
ALEPHONE_DEPENDENCIES = asio boost libcurl libminiupnpc libpng libsndfile openal sdl2
ALEPHONE_DEPENDENCIES += sdl2_image sdl2_ttf zlib
ALEPHONE_DEPENDENCIES += host-autoconf-archive host-pkgconf
ALEPHONE_EMULATOR_INFO = alephone.emulator.yml

ALEPHONE_AUTORECONF = YES
ALEPHONE_AUTORECONF_OPTS = --include=$(HOST_DIR)/share/autoconf-archive
ALEPHONE_CONF_OPTS += --with-boost="$(STAGING_DIR)/usr"

# the OpenGL renderer is built when GL/gl.h is found, and then needs GL/glu.h
ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
ALEPHONE_DEPENDENCIES += libgl libglu
endif

$(eval $(autotools-package))
$(eval $(emulator-info-package))
