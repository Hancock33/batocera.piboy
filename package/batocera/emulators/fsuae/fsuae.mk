################################################################################
#
# fsuae
#
################################################################################
# Version: Commits on Dec 09, 2026
FSUAE_VERSION = v5.0.8
FSUAE_SITE = $(call github,FrodeSolheim,fs-uae,$(FSUAE_VERSION))
FSUAE_LICENSE = GPL-2.0
FSUAE_DEPENDENCIES += flac freetype harfbuzz libcapsimage libgl libglib2 libmpeg2 libpng
FSUAE_DEPENDENCIES += mpg123 python3 sdl3 sdl3_image zlib zstd
FSUAE_DEPENDENCIES += host-gettext host-pkgconf host-python3 host-zip
FSUAE_EMULATOR_INFO = fsuae.emulator.yml

FSUAE_AUTORECONF = YES

# byte-compiles the Python code at install, so it must match the target Python
FSUAE_CONF_ENV += PYTHON="$(HOST_DIR)/bin/python3"

FSUAE_CONF_OPTS += --disable-static

ifeq ($(BR2_PACKAGE_LIBPCAP),y)
FSUAE_DEPENDENCIES += libpcap
FSUAE_CONF_OPTS += --with-pcap
else
FSUAE_CONF_OPTS += --without-pcap
endif

ifeq ($(BR2_PACKAGE_LIBPORTMIDI),y)
FSUAE_DEPENDENCIES += libportmidi
FSUAE_CONF_OPTS += --with-midi
else
FSUAE_CONF_OPTS += --without-midi
endif

$(eval $(autotools-package))
$(eval $(emulator-info-package))
