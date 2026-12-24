################################################################################
#
# stuntcar
#
################################################################################
# Version: Commits on Dec 19, 2026
STUNTCAR_VERSION = bceb480a15231fdce4ab5e07d3ab886dc021bae6
STUNTCAR_SITE = $(call github,ptitSeb,stuntcarremake,$(STUNTCAR_VERSION))
STUNTCAR_LICENSE = LGPL-3.0+
STUNTCAR_LICENSE_FILES = LICENSE
STUNTCAR_DEPENDENCIES = glm openal sdl2 sdl2_ttf
STUNTCAR_EMULATOR_INFO = stuntcar.emulator.yml

STUNTCAR_CONF_OPTS += -DSTUNT_SDL2=ON

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
STUNTCAR_DEPENDENCIES += libgl
endif

define STUNTCAR_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/stuntcar
	$(INSTALL) -D -m 0754 $(@D)/stuntcarracer $(TARGET_DIR)/usr/share/stuntcar/stuntcar
	cp -a $(@D)/Bitmap $(TARGET_DIR)/usr/share/stuntcar/
	cp -a $(@D)/Sounds $(TARGET_DIR)/usr/share/stuntcar/
	cp -a $(@D)/Tracks $(TARGET_DIR)/usr/share/stuntcar/
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/stuntcar $(@D)/DejaVuSans-Bold.ttf
	# install media
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/stuntcar
	cp -a  $(STUNTCAR_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/stuntcar/
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(STUNTCAR_PKGDIR)/stuntcar.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
