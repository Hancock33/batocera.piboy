################################################################################
#
# vkquake
#
################################################################################
# Version: Commits on Dec 15, 2026
VKQUAKE_VERSION = 1.38.0
VKQUAKE_SITE = $(call github,Novum,vkQuake,$(VKQUAKE_VERSION))
VKQUAKE_LICENSE = GPL-2.0
VKQUAKE_LICENSE_FILES = LICENSE.txt
VKQUAKE_DEPENDENCIES = alsa-lib flac glslang libvorbis mpg123 opus
VKQUAKE_DEPENDENCIES += opusfile sdl3 spirv-tools vulkan-headers vulkan-loader
VKQUAKE_DEPENDENCIES += host-glslang host-spirv-tools
VKQUAKE_EMULATOR_INFO = vkquake.emulator.yml

VKQUAKE_CONF_OPTS += -Ddo_userdirs=disabled

define VKQUAKE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/vkquake $(TARGET_DIR)/usr/bin/
endef

$(eval $(meson-package))
$(eval $(emulator-info-package))
