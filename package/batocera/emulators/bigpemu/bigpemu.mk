################################################################################
#
# bigpemu
#
################################################################################
# Version: Commits on May 10, 2026
BIGPEMU_VERSION = v1221
BIGPEMU_SOURCE = BigPEmu_$(BIGPEMU_ARCH)_$(BIGPEMU_VERSION).tar.gz
BIGPEMU_SITE = https://www.richwhitehouse.com/jaguar/builds
BIGPEMU_LICENSE = PROPRIETARY
BIGPEMU_DEPENDENCIES = sdl2
BIGPEMU_EMULATOR_INFO = bigpemu.emulator.yml

ifeq ($(BR2_aarch64),y)
BIGPEMU_ARCH = LinuxARM64
else
BIGPEMU_ARCH = Linux64
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
BIGPEMU_DEPENDENCIES += libgl
endif

define BIGPEMU_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/bin/bigpemu
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/bigpemu
	cp -a $(@D)/* $(TARGET_DIR)/usr/bin/bigpemu/
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
