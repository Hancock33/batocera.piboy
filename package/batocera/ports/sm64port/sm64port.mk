################################################################################
#
# sm64port
#
################################################################################
# Version: Commits on Dec 17, 2024
SM64PORT_VERSION = d7ca2c04364a6dd0dac58b47151e04e26887e6f0
SM64PORT_SITE = $(call github,sm64pc,sm64ex,$(SM64PORT_VERSION))
SM64PORT_DEPENDENCIES = sdl2
SM64PORT_DEPENDENCIES += host-pkgconf
SM64PORT_EMULATOR_INFO = sm64.emulator.yml

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
SM64PORT_DEPENDENCIES += libgl
endif

# Only the regions with a ROM to take the assets from are built
SM64PORT_ROM_DIR = /mnt/smb/sm64
SM64PORT_REGIONS = $(foreach region,eu jp us,$(if $(wildcard $(SM64PORT_ROM_DIR)/baserom.$(region).z64),$(region)))

define SM64PORT_BUILD_CMDS
	@test -n "$(strip $(SM64PORT_REGIONS))" || { echo "sm64port: no baserom.<eu|jp|us>.z64 in $(SM64PORT_ROM_DIR)" >&2; exit 1; }
	$(MAKE) -C $(@D)/tools/audiofile
	$(MAKE) -C $(@D)/tools
	$(foreach region,$(SM64PORT_REGIONS), \
		cp $(SM64PORT_ROM_DIR)/baserom.$(region).z64 $(@D)/$(sep) \
		$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ EXTERNAL_DATA=1 VERSION=$(region) BETTERCAMERA=1 NODRAWINGDISTANCE=1 TEXTURE_FIX=1 EXT_OPTIONS_MENU=1 OPT_FLAGS="$(TARGET_OPTIMIZATION)"$(sep))
endef

define SM64PORT_INSTALL_TARGET_CMDS
	$(foreach region,$(SM64PORT_REGIONS),\
		$(INSTALL) -D $(@D)/build/$(region)_pc/sm64.$(region)* $(TARGET_DIR)/usr/bin/sm64.$(region)$(sep))
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
