################################################################################
#
# vice
#
################################################################################
# Version: Commits on Dec 23, 2026
VICE_VERSION = r46552
VICE_SITE = $(call github,VICE-Team,svn-mirror,$(VICE_VERSION))
VICE_LICENSE = GPL-2.0+
VICE_LICENSE_FILES = vice/COPYING
VICE_DEPENDENCIES = alsa-lib flac giflib lame libcurl libogg libpng libvorbis
VICE_DEPENDENCIES += sdl2 sdl2_image zlib
VICE_DEPENDENCIES += host-autoconf host-automake host-bison host-dos2unix host-flex host-xa
VICE_EMULATOR_INFO = vice.emulator.yml

VICE_SUBDIR = vice

VICE_CONF_OPTS += --disable-html-docs
VICE_CONF_OPTS += --disable-option-checking
VICE_CONF_OPTS += --enable-midi
VICE_CONF_OPTS += --enable-sdl2ui
VICE_CONF_OPTS += --enable-x64
VICE_CONF_OPTS += --with-alsa
VICE_CONF_OPTS += --with-fastsid
VICE_CONF_OPTS += --with-flac
VICE_CONF_OPTS += --with-gif
VICE_CONF_OPTS += --with-lame
VICE_CONF_OPTS += --with-png
VICE_CONF_OPTS += --with-sdlsound
VICE_CONF_OPTS += --with-vorbis
VICE_CONF_OPTS += --without-pulse

ifeq ($(BR2_PACKAGE_MPG123),y)
VICE_CONF_OPTS += --with-mpg123
VICE_DEPENDENCIES += mpg123
endif

ifeq ($(BR2_PACKAGE_LIBUSB),y)
VICE_DEPENDENCIES += libusb
else
VICE_CONF_OPTS += --without-libusb
endif

define VICE_AUTOGEN
	cd $(VICE_SRCDIR) && PATH=$(BR_PATH) ./autogen.sh
endef
VICE_PRE_CONFIGURE_HOOKS += VICE_AUTOGEN

$(eval $(autotools-package))
$(eval $(emulator-info-package))
