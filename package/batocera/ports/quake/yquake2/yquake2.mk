################################################################################
#
# yquake2
#
################################################################################
# Version: Commits on Dec 28, 2026
YQUAKE2_VERSION = 68150cd4ed4232d9c9f4f59d0bf8e0882036ff33
YQUAKE2_SITE = $(call github,yquake2,yquake2remaster,$(YQUAKE2_VERSION))
YQUAKE2_LICENSE = GPL-2.0
YQUAKE2_LICENSE_FILES = LICENSE
YQUAKE2_EMULATOR_INFO = yquake2.emulator.yml

ifeq ($(BR2_PACKAGE_SDL3),y)
YQUAKE2_DEPENDENCIES += sdl3
else
YQUAKE2_DEPENDENCIES += sdl2
YQUAKE2_CONF_OPTS += -DSDL3_SUPPORT=OFF
endif

ifeq ($(BR2_PACKAGE_OPENAL),y)
YQUAKE2_DEPENDENCIES += openal
else
YQUAKE2_CONF_OPTS += -DOPENAL_SUPPORT=OFF
endif

ifeq ($(BR2_PACKAGE_LIBCURL),y)
YQUAKE2_DEPENDENCIES += libcurl
else
YQUAKE2_CONF_OPTS += -DCURL_SUPPORT=OFF
endif

# The model viewer is not installed, but needs desktop OpenGL to configure
YQUAKE2_CONF_OPTS += -DVIEWER=OFF

# Most renderers default to ON, so the unsupported ones have to be switched off
ifeq ($(BR2_PACKAGE_HAS_LIBGLES),y)
YQUAKE2_CONF_OPTS += -DGLES1_RENDERER=ON
else
YQUAKE2_CONF_OPTS += -DGLES1_RENDERER=OFF
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
YQUAKE2_DEPENDENCIES += libgl
YQUAKE2_CONF_OPTS += -DGL1_RENDERER=ON
YQUAKE2_CONF_OPTS += -DGL3_RENDERER=ON
else
YQUAKE2_CONF_OPTS += -DGL1_RENDERER=OFF
YQUAKE2_CONF_OPTS += -DGL3_RENDERER=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
YQUAKE2_CONF_OPTS += -DGL4_RENDERER=ON
else
YQUAKE2_CONF_OPTS += -DGL4_RENDERER=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_GLES3),y)
YQUAKE2_CONF_OPTS += -DGLES3_RENDERER=ON
else
YQUAKE2_CONF_OPTS += -DGLES3_RENDERER=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
YQUAKE2_DEPENDENCIES += vulkan-headers
YQUAKE2_CONF_OPTS += -DVK_RENDERER=ON
else
YQUAKE2_CONF_OPTS += -DVK_RENDERER=OFF
endif

define YQUAKE2_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/yquake2/baseq2
	$(INSTALL) -D $(@D)/release/quake2                 $(TARGET_DIR)/usr/bin/yquake2/
	$(INSTALL) -D -m 0644 $(@D)/release/ref_*.so       $(TARGET_DIR)/usr/bin/yquake2/
	$(INSTALL) -D -m 0644 $(@D)/release/baseq2/game.so $(TARGET_DIR)/usr/bin/yquake2/baseq2/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
