################################################################################
#
# stuntcar
#
################################################################################
# Version: Commits on Dec 11, 2026
STUNTCAR_VERSION = 56e85d66d46af97706a2e09d70f09bc64e142483
STUNTCAR_SITE = $(call github,ptitSeb,stuntcarremake,$(STUNTCAR_VERSION))
STUNTCAR_EMULATOR_INFO = stuntcar.emulator.yml
STUNTCAR_DEPENDENCIES = sdl2 sdl2_mixer sdl2_ttf openal
STUNTCAR_LICENSE = GPL-2.0

STUNTCAR_CONF_OPTS += -DSTUNT_SDL2=ON

define STUNTCAR_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/stuntcar
	$(INSTALL) -m 0754 -D $(@D)/stuntcarracer $(TARGET_DIR)/usr/share/stuntcar/stuntcar
	cp -av $(@D)/Bitmap $(TARGET_DIR)/usr/share/stuntcar/
	cp -av $(@D)/Sounds $(TARGET_DIR)/usr/share/stuntcar/
	cp -av $(@D)/Tracks $(TARGET_DIR)/usr/share/stuntcar/
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/stuntcar $(@D)/DejaVuSans-Bold.ttf
	# install media
	mkdir -p $(TARGET_DIR)/usr/share/emulationstation/ports/stuntcar
	cp -a  $(STUNTCAR_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/stuntcar/
	# evmap config
	$(INSTALL) -m 0644 -D -t $(TARGET_DIR)/usr/share/evmapy $(STUNTCAR_PKGDIR)/stuntcar.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
