################################################################################
#
# yabasanshiro
#
################################################################################
# Version: Commits on Dec 22, 2026
YABASANSHIRO_VERSION = 1.9.6.22
YABASANSHIRO_GIT_SHA1 = 2703aad
YABASANSHIRO_SITE = $(call github,Hancock33,yabause,$(YABASANSHIRO_VERSION))
YABASANSHIRO_LICENSE = GPL-2.0
YABASANSHIRO_LICENSE_FILES = LICENSE yabause/COPYING.txt
YABASANSHIRO_DEPENDENCIES = libegl libgles libpng openal sdl2 zlib
YABASANSHIRO_DEPENDENCIES += glm shaderc vulkan-headers vulkan-loader
YABASANSHIRO_EMULATOR_INFO = yabasanshiro.emulator.yml

YABASANSHIRO_SUBDIR = yabause

YABASANSHIRO_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
YABASANSHIRO_CONF_OPTS += -DCMAKE_INSTALL_PREFIX="/usr/bin/yabasanshiro"
YABASANSHIRO_CONF_OPTS += -DHOST_CC=$(HOSTCC_NOCCACHE)
YABASANSHIRO_CONF_OPTS += -DUSE_EGL=ON
YABASANSHIRO_CONF_OPTS += -DYAB_GIT_SHA1=$(YABASANSHIRO_GIT_SHA1)
YABASANSHIRO_CONF_OPTS += -DYAB_INPUT_CONFIG_PATH=/userdata/system/configs/yabasanshiro/input.cfg
YABASANSHIRO_CONF_OPTS += -DYAB_PORTS=retro_arena
YABASANSHIRO_CONF_OPTS += -DYAB_WANT_DYNAREC_DEVMIYAX=ON
YABASANSHIRO_CONF_OPTS += -DYAB_WANT_VULKAN=ON

ifeq ($(BR2_x86_64),y)
YABASANSHIRO_DEPENDENCIES += host-nasm
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
YABASANSHIRO_DEPENDENCIES += xlib_libXrandr
endif

$(eval $(cmake-package))
$(eval $(emulator-info-package))
