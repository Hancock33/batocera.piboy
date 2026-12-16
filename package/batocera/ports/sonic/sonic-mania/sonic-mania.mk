################################################################################
#
# sonic-mania
#
################################################################################
# Version: Commits on Dec 10, 2026
SONIC_MANIA_VERSION = a6daef9262660291bcb52571c52eb57bf19ee60c
SONIC_MANIA_SITE = https://github.com/RSDKModding/Sonic-Mania-Decompilation
SONIC_MANIA_SITE_METHOD = git
SONIC_MANIA_GIT_SUBMODULES = YES
SONIC_MANIA_LICENSE = Custom
SONIC_MANIA_DEPENDENCIES += libogg libtheora portaudio sdl2
SONIC_MANIA_EMULATOR_INFO = sonicmania.emulator.yml

SONIC_MANIA_SUPPORTS_IN_SOURCE_BUILD = NO

SONIC_MANIA_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
SONIC_MANIA_CONF_OPTS += -DGAME_STATIC=ON
SONIC_MANIA_CONF_OPTS += -DGAME_INCLUDE_EDITOR=OFF
SONIC_MANIA_CONF_OPTS += -DRETRO_OUTPUT_NAME=sonic-mania
SONIC_MANIA_CONF_OPTS += -DRETRO_SUBSYSTEM=SDL2

define SONIC_MANIA_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/dependencies/RSDKv5/sonic-mania $(TARGET_DIR)/usr/bin/sonic-mania
	# OpenGL shaders aren't in Data.rsdk, so ship them as a mod like upstream does
	$(INSTALL) -d $(TARGET_DIR)/usr/share/sonic-mania/mods/GLShaders/Data/Shaders/OGL
	$(INSTALL) -m 0644 $(@D)/dependencies/RSDKv5/RSDKv5/Shaders/OGL/* $(TARGET_DIR)/usr/share/sonic-mania/mods/GLShaders/Data/Shaders/OGL/
	printf "Name=GLShaders\nDescription=OGLShaders\nAuthor=Ducky\nVersion=1.0.0\nTargetVersion=-1\n" > $(TARGET_DIR)/usr/share/sonic-mania/mods/GLShaders/mod.ini
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
