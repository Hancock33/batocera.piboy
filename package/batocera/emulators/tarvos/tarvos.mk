################################################################################
#
# tarvos
#
################################################################################
# Version: Commits on Dec 27, 2026
TARVOS_VERSION = 2.0.3
TARVOS_GIT_SHA1 = e97a7f2
TARVOS_SITE = $(call github,Hancock33,tarvos,$(TARVOS_VERSION))
TARVOS_LICENSE = GPL-3.0
TARVOS_LICENSE_FILES = LICENSE yabause/COPYING.txt
TARVOS_DEPENDENCIES = glm libegl libgles libpng openal sdl3 shaderc vulkan-headers
TARVOS_DEPENDENCIES += vulkan-loader zlib
TARVOS_EMULATOR_INFO = tarvos.emulator.yml

TARVOS_SUBDIR = yabause

TARVOS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
TARVOS_CONF_OPTS += -DCMAKE_INSTALL_PREFIX="/usr/bin"
TARVOS_CONF_OPTS += -DHOST_CC=$(HOSTCC_NOCCACHE)
TARVOS_CONF_OPTS += -DYAB_GIT_SHA1=$(TARVOS_GIT_SHA1)
TARVOS_CONF_OPTS += -DYAB_INPUT_CONFIG_PATH=/userdata/system/configs/yabasanshiro/input.cfg
TARVOS_CONF_OPTS += -DYAB_PORTS=retro_arena
TARVOS_CONF_OPTS += -DYAB_WANT_DYNAREC_DEVMIYAX=ON
TARVOS_CONF_OPTS += -DYAB_WANT_VULKAN=ON

ifeq ($(BR2_x86_64),y)
TARVOS_DEPENDENCIES += host-nasm
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
TARVOS_DEPENDENCIES += xlib_libXrandr
endif

$(eval $(cmake-package))
$(eval $(emulator-info-package))
