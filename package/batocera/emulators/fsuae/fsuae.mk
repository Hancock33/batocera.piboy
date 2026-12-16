################################################################################
#
# fsuae
#
################################################################################
# Version: Commits on Dec 10, 2026
FSUAE_VERSION = v5.0.8
FSUAE_SITE = $(call github,FrodeSolheim,fs-uae,$(FSUAE_VERSION))
FSUAE_LICENSE = GPL-2.0
FSUAE_DEPENDENCIES += flac freetype harfbuzz libcapsimage libglib2 libmpeg2 libpng
FSUAE_DEPENDENCIES += mpg123 openal python3 sdl3 sdl3_image zlib zstd
FSUAE_DEPENDENCIES += host-zip
FSUAE_EMULATOR_INFO = fsuae.emulator.yml

FSUAE_AUTORECONF = YES

FSUAE_CONF_OPTS += --disable-static

FSUAE_MAKE_OPTS += \
	CXX_FOR_BUILD="$(HOSTCXX)" \
	CC_FOR_BUILD="$(HOSTCC)" \
	CXXFLAGS_FOR_BUILD="$(HOST_CXXFLAGS)" \
	CPPFLAGS_FOR_BUILD="$(HOST_CPPFLAGS)" \
	LDFLAGS_FOR_BUILD="$(HOST_LDFLAGS)"

define FSUAE_INSTALL_EVMAPY
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/evmapy $(FSUAE_PKGDIR)/*.keys
endef

define FSUAE_INSTALL_INPUT_DATA
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fs-uae/input
	cp -r $(@D)/share/fs-uae/input/* $(TARGET_DIR)/usr/share/fs-uae/input/
endef

define FSUAE_INSTALL_THEME
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fs-uae/fsemu-classic
	cp -r $(FSUAE_PKGDIR)/fsemu-classic/* \
		$(TARGET_DIR)/usr/share/fs-uae/fsemu-classic/
endef

FSUAE_POST_INSTALL_TARGET_HOOKS += FSUAE_INSTALL_EVMAPY FSUAE_INSTALL_INPUT_DATA FSUAE_INSTALL_THEME

$(eval $(autotools-package))
$(eval $(emulator-info-package))
