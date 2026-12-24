################################################################################
#
# avp
#
################################################################################
# Version: Commits on Nov 09, 2026
AVP_VERSION = 3492a6823b5889c29bd769ba45d82008d6593a18
AVP_SITE = $(call github,atsb,NakedAVP,$(AVP_VERSION))
AVP_LICENSE = GPL-2.0
AVP_DEPENDENCIES = ffmpeg sdl3
AVP_DEPENDENCIES += host-pkgconf
AVP_EMULATOR_INFO = avp.emulator.yml

AVP_SUPPORTS_IN_SOURCE_BUILD = NO

AVP_CONF_OPTS += -DOPENGL_TYPE=AUTO

# AUTO uses desktop OpenGL when it is there, OpenGL ES otherwise
ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
AVP_DEPENDENCIES += libgl
else ifeq ($(BR2_PACKAGE_HAS_LIBGLES),y)
AVP_DEPENDENCIES += libegl libgles
endif

define AVP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0754 $(@D)/buildroot-build/avp $(TARGET_DIR)/usr/bin/avp
	# bloom shaders, found through the working directory set by the launcher
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/avp/shaders $(@D)/shaders/*
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(AVP_PKGDIR)/avp.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
