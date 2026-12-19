################################################################################
#
# sonic3-air
#
################################################################################
# Version: Commits on Aug 15, 2026
SONIC3_AIR_VERSION = v26.08.15.0-test
SONIC3_AIR_SITE = $(call github,Eukaryot,sonic3air,$(SONIC3_AIR_VERSION))
SONIC3_AIR_LICENSE = GPL-3.0
SONIC3_AIR_LICENSE_FILES = COPYING.txt
SONIC3_AIR_EMULATOR_INFO = sonic3-air.emulator.yml
# CMakeLists.txt in subfolder
SONIC3_AIR_SUBDIR = Oxygen/sonic3air/build/_cmake

SONIC3_AIR_DEPENDENCIES += alsa-lib libcurl libgl libglu pulseaudio sdl2 xlib_libXcomposite
SONIC3_AIR_DEPENDENCIES += xlib_libXxf86vm

SONIC3_AIR_SUPPORTS_IN_SOURCE_BUILD = NO

SONIC3_AIR_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
SONIC3_AIR_CONF_OPTS += -DUSE_SYSTEM_SDL=ON
SONIC3_AIR_CONF_OPTS += -DUSE_DISCORD=OFF

define SONIC3_AIR_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/bin/sonic3-air
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/sonic3-air
	# copy binary
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/bin/sonic3-air $(@D)/Oxygen/sonic3air/sonic3air_linux
	# copy config files
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/bin/sonic3-air $(@D)/Oxygen/sonic3air/config.json $(@D)/Oxygen/sonic3air/oxygenproject.json
	# copy game resource files
	cp -r $(@D)/Oxygen/sonic3air/data $(TARGET_DIR)/usr/bin/sonic3-air
	cp -r $(@D)/Oxygen/oxygenengine/data $(TARGET_DIR)/usr/bin/sonic3-air
	cp -r $(@D)/Oxygen/sonic3air/scripts $(TARGET_DIR)/usr/bin/sonic3-air
	cp -r $(@D)/Oxygen/sonic3air/saves $(TARGET_DIR)/usr/bin/sonic3-air
	# engine data, found by the game as ../oxygenengine relative to the binary
	rm -rf $(TARGET_DIR)/usr/bin/oxygenengine
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/oxygenengine
	cp -r $(@D)/Oxygen/oxygenengine/data $(TARGET_DIR)/usr/bin/oxygenengine
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
