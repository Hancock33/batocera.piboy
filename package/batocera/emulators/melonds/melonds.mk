################################################################################
#
# melonds
#
################################################################################
# Version: Commits on Dec 10, 2026
MELONDS_VERSION = 068ef39083b4983819ee4ee25c748ff4be59f049
MELONDS_SITE = $(call github,melonDS-emu,melonDS,$(MELONDS_VERSION))
MELONDS_LICENSE = GPL-2.0
MELONDS_DEPENDENCIES += ecm enet libarchive libepoxy qt6base
MELONDS_DEPENDENCIES += qt6multimedia qt6svg sdl2 slirp
MELONDS_EMULATOR_INFO = melonds.emulator.yml

MELONDS_SUPPORTS_IN_SOURCE_BUILD = NO

MELONDS_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
MELONDS_CONF_OPTS += -DUSE_QT6=ON

ifeq ($(BR2_PACKAGE_WAYLAND),y)
MELONDS_CONF_OPTS += -DENABLE_WAYLAND=ON
else
MELONDS_CONF_OPTS += -DENABLE_WAYLAND=OFF
endif

define MELONDS_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -D $(@D)/buildroot-build/melonDS $(TARGET_DIR)/usr/bin/melonDS
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
