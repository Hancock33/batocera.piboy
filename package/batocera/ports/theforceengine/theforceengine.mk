################################################################################
#
# theforceengine
#
################################################################################
# Version: Commits on Dec 23, 2026
THEFORCEENGINE_VERSION = v.1.30.100
THEFORCEENGINE_SITE = $(call github,TheForceEngine,TheForceEngine,$(THEFORCEENGINE_VERSION))
THEFORCEENGINE_LICENSE = GPL-2.0
THEFORCEENGINE_LICENSE_FILES = LICENSE
THEFORCEENGINE_DEPENDENCIES = sdl2 sdl2_image
THEFORCEENGINE_EMULATOR_INFO = theforceengine.emulator.yml

# be sure to update batocera-launch if the patch version changes
THEFORCEENGINE_PATCH_VERSION = df_patch4
THEFORCEENGINE_PATCH_SOURCE = $(THEFORCEENGINE_PATCH_VERSION).zip
THEFORCEENGINE_EXTRA_DOWNLOADS = https://df-21.net/downloads/patches/$(THEFORCEENGINE_PATCH_VERSION)/$(THEFORCEENGINE_PATCH_SOURCE)

THEFORCEENGINE_SUPPORTS_IN_SOURCE_BUILD = NO
THEFORCEENGINE_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE
THEFORCEENGINE_CONF_OPTS += -DENABLE_EDITOR=ON

ifeq ($(BR2_PACKAGE_RTMIDI),y)
THEFORCEENGINE_DEPENDENCIES += rtmidi
THEFORCEENGINE_CONF_OPTS += -DENABLE_SYSMIDI=ON
else
THEFORCEENGINE_CONF_OPTS += -DENABLE_SYSMIDI=OFF
endif

THEFORCEENGINE_CONF_INIT = $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/theforceengine/
THEFORCEENGINE_DATA = $(TARGET_DIR)/usr/share/TheForceEngine/

define THEFORCEENGINE_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(THEFORCEENGINE_CONF_INIT)
	$(INSTALL) -d $(THEFORCEENGINE_DATA)
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/theforceengine $(TARGET_DIR)/usr/bin/theforceengine
	# users can add their own mods and soundfonts, and the game only looks in the first folder it finds
	rsync -arv --exclude 'CMakeLists.txt' $(@D)/TheForceEngine/Mods $(THEFORCEENGINE_CONF_INIT)
	rsync -arv $(@D)/TheForceEngine/SoundFonts $(THEFORCEENGINE_CONF_INIT)
	# read-only data, kept out of the user folder so that it always matches the game
	rsync -arv $(@D)/TheForceEngine/Captions         $(THEFORCEENGINE_DATA)
	rsync -arv $(@D)/TheForceEngine/Documentation    $(THEFORCEENGINE_DATA)
	rsync -arv $(@D)/TheForceEngine/ExternalData     $(THEFORCEENGINE_DATA)
	rsync -arv $(@D)/TheForceEngine/Fonts            $(THEFORCEENGINE_DATA)
	rsync -arv $(@D)/TheForceEngine/Shaders          $(THEFORCEENGINE_DATA)
	rsync -arv $(@D)/TheForceEngine/UI_Images        $(THEFORCEENGINE_DATA)
	rsync -arv $(@D)/TheForceEngine/UI_Text          $(THEFORCEENGINE_DATA)
endef

define THEFORCEENGINE_PATCH_ZIP
	$(INSTALL) -D -m 0644 -t $(THEFORCEENGINE_CONF_INIT)/Mods $(THEFORCEENGINE_DL_DIR)/$(THEFORCEENGINE_PATCH_SOURCE)
endef

define THEFORCEENGINE_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(THEFORCEENGINE_PKGDIR)/theforceengine.keys
endef

THEFORCEENGINE_POST_INSTALL_TARGET_HOOKS += THEFORCEENGINE_PATCH_ZIP
THEFORCEENGINE_POST_INSTALL_TARGET_HOOKS += THEFORCEENGINE_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
