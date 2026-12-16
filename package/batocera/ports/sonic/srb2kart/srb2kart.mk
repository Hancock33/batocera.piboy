################################################################################
#
# srb2kart
#
################################################################################
# Version: Commits on Mar 31, 2024
SRB2KART_VERSION = 44b4a6852858eebba5f9f50da2ac9f4b2889ad1a
SRB2KART_SITE = $(call github,STJr,Kart-Public,$(SRB2KART_VERSION))
SRB2KART_LICENSE = GPL-2.0
SRB2KART_DEPENDENCIES = libgme sdl2 sdl2_mixer
SRB2KART_EMULATOR_INFO = srb2kart.emulator.yml

SRB2KART_SUPPORTS_IN_SOURCE_BUILD = NO

define SRB2KART_ASSETS
	$(INSTALL) -d $(@D)/assets/installer
	cp -avr /home/lee/srb2kart/* $(@D)/assets/installer
	$(SED) 's/-Wno-trigraphs//g' $(@D)/src/CMakeLists.txt
endef

SRB2KART_POST_EXTRACT_HOOKS += SRB2KART_ASSETS

define SRB2KART_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0754 -D $(@D)/buildroot-build/bin/srb2kart $(TARGET_DIR)/usr/bin/srb2kart
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
