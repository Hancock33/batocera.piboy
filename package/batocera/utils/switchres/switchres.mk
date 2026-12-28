################################################################################
#
# switchres
#
################################################################################
# Version: Commits on Mar 19, 2026
SWITCHRES_VERSION = v2.2.2
SWITCHRES_SITE = $(call github,antonioginer,switchres,$(SWITCHRES_VERSION))
SWITCHRES_LICENSE = GPL-2.0+
SWITCHRES_DEPENDENCIES = libdrm sdl2 sdl2_ttf
SWITCHRES_DEPENDENCIES += host-pkgconf

SWITCHRES_INSTALL_STAGING = YES
SWITCHRES_LIB_VERSION = $(patsubst v%,%,$(SWITCHRES_VERSION))

ifeq ($(BR2_PACKAGE_XLIB_LIBXRANDR),y)
SWITCHRES_DEPENDENCIES += xlib_libXrandr
endif

# the makefile sets its own flags and ignores ours
define SWITCHRES_SET_OPTIMIZATION
	$(SED) 's|^CPPFLAGS = -O3|CPPFLAGS = $(TARGET_CXXFLAGS)|' $(@D)/makefile
endef
SWITCHRES_POST_PATCH_HOOKS += SWITCHRES_SET_OPTIMIZATION

define SWITCHRES_BUILD_CMDS
	# Cross-compile standalone and libswitchres
	cd $(@D) && \
		PATH="$(HOST_DIR)/bin:$$PATH" \
		CC="$(TARGET_CC)" \
		CXX="$(TARGET_CXX)" \
		AR="$(TARGET_AR)" \
		PREFIX="$(STAGING_DIR)/usr" \
		PKG_CONFIG_PATH="$(STAGING_DIR)/usr/lib/pkgconfig" \
		$(MAKE) all grid
endef

define SWITCHRES_INSTALL_STAGING_CMDS
	cd $(@D) && \
		PATH="$(HOST_DIR)/bin:$$PATH" \
		CC="$(TARGET_CC)" \
		CXX="$(TARGET_CXX)" \
		PREFIX="$(STAGING_DIR)/usr" \
		PKG_CONFIG_PATH="$(STAGING_DIR)/usr/lib/pkgconfig" \
		$(MAKE) install
endef

define SWITCHRES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/libswitchres.so.$(SWITCHRES_LIB_VERSION) $(TARGET_DIR)/usr/lib/libswitchres.so.$(SWITCHRES_LIB_VERSION)
	ln -sf libswitchres.so.$(SWITCHRES_LIB_VERSION) $(TARGET_DIR)/usr/lib/libswitchres.so.2
	ln -sf libswitchres.so.2 $(TARGET_DIR)/usr/lib/libswitchres.so
	$(INSTALL) -D -m 0755 $(@D)/switchres $(TARGET_DIR)/usr/bin/switchres
	$(INSTALL) -D -m 0755 $(@D)/grid $(TARGET_DIR)/usr/bin/grid
	$(INSTALL) -D -m 0644 $(@D)/switchres.ini $(TARGET_DIR)/etc/switchres.ini
	(echo "#!/usr/bin/env python"; echo; cat $(@D)/geometry.py) > $(TARGET_DIR)/usr/bin/geometry
	chmod 0755 $(TARGET_DIR)/usr/bin/geometry
endef

$(eval $(generic-package))
