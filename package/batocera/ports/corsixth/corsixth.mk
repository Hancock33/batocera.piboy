################################################################################
#
# corsixth
#
################################################################################
# Version: Commits on Nov 15, 2026
CORSIXTH_VERSION = v0.70.3
CORSIXTH_SITE = $(call github,CorsixTH,CorsixTH,$(CORSIXTH_VERSION))
CORSIXTH_LICENSE = MIT
CORSIXTH_LICENSE_FILES = LICENSE.txt
CORSIXTH_DEPENDENCIES = ffmpeg freetype libpng lpeg lua luafilesystem rtmidi sdl2
CORSIXTH_DEPENDENCIES += sdl2_mixer zlib
CORSIXTH_EMULATOR_INFO = corsixth.emulator.yml

CORSIXTH_SUPPORTS_IN_SOURCE_BUILD = NO

CORSIXTH_CONF_OPTS += -DWITH_LUAJIT=OFF
CORSIXTH_CONF_OPTS += -DWITH_UPDATE_CHECK=OFF

define CORSIXTH_INSTALL_EVMAPY
	# evmap config
	$(INSTALL) -D -m 0644 $(CORSIXTH_PKGDIR)/corsixth.keys $(TARGET_DIR)/usr/share/evmapy/corsixth.keys
	$(INSTALL) -D -m 0644 $(CORSIXTH_PKGDIR)/corsixth.keys $(TARGET_DIR)/usr/share/evmapy/themehospital.keys
endef

CORSIXTH_POST_INSTALL_TARGET_HOOKS += CORSIXTH_INSTALL_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
