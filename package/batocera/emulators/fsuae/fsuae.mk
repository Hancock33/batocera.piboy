################################################################################
#
# fsuae
#
################################################################################
# Version: Commits on Sept 07, 2025
FSUAE_VERSION = v3.2.35
FSUAE_SITE = $(call github,FrodeSolheim,fs-uae,$(FSUAE_VERSION))
FSUAE_LICENSE = GPL-2.0
FSUAE_DEPENDENCIES += libcapsimage libglib2 libmpeg2 libpng openal sdl2 sdl2_ttf zlib
FSUAE_DEPENDENCIES += host-zip
FSUAE_EMULATOR_INFO = fsuae.emulator.yml

FSUAE_AUTORECONF = YES

FSUAE_CONF_OPTS += --disable-static

FSUAE_MAKE_OPTS += CXX_FOR_BUILD="$(HOSTCXX)"
FSUAE_MAKE_OPTS += CC_FOR_BUILD="$(HOSTCC)"
FSUAE_MAKE_OPTS += CXXFLAGS_FOR_BUILD="$(HOST_CXXFLAGS)"
FSUAE_MAKE_OPTS += CPPFLAGS_FOR_BUILD="$(HOST_CPPFLAGS)"
FSUAE_MAKE_OPTS += LDFLAGS_FOR_BUILD="$(HOST_LDFLAGS)"

define FSUAE_INSTALL_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(FSUAE_PKGDIR)/*.keys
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
