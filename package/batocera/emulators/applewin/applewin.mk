################################################################################
#
# applewin
#
################################################################################
# Version: Commits on Dec 14, 2026
APPLEWIN_VERSION = f02b748cd8ff07e4bd01837c3eb7e3a097878246
APPLEWIN_SITE = https://github.com/audetto/AppleWin.git
APPLEWIN_SITE_METHOD = git
APPLEWIN_GIT_SUBMODULES = YES
APPLEWIN_LICENSE = GPL-2.0
APPLEWIN_DEPENDENCIES = libpcap sdl2 sdl2_image slirp
APPLEWIN_DEPENDENCIES += host-xxd
APPLEWIN_EMULATOR_INFO = applewin.emulator.yml applewin.libretro.core.yml

APPLEWIN_SUPPORTS_IN_SOURCE_BUILD = NO

APPLEWIN_CONF_OPTS += -DBUILD_SA2=ON
APPLEWIN_CONF_OPTS += -DBUILD_LIBRETRO=ON

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
APPLEWIN_CONF_OPTS += -DSA2_OPENGL=ON
else
APPLEWIN_CONF_OPTS += -DSA2_OPENGL=OFF
endif

define APPLEWIN_INSTALL_TARGET_CMDS
	# libretro core
	$(INSTALL) -D $(@D)/buildroot-build/source/frontends/libretro/applewin_libretro.so $(TARGET_DIR)/usr/lib/libretro/applewin_libretro.so
	$(INSTALL) -D -m 0644 $(@D)/buildroot-build/source/frontends/libretro/applewin_libretro.info $(TARGET_DIR)/usr/share/libretro/info/applewin_libretro.info
	# standalone core
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/sa2 $(TARGET_DIR)/usr/bin/applewin
	$(INSTALL) -d $(TARGET_DIR)/usr/share/applewin
	cp -r $(@D)/resource/* $(TARGET_DIR)/usr/share/applewin/
	rm -f $(TARGET_DIR)/usr/share/applewin/resource.h
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
