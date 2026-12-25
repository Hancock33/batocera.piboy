################################################################################
#
# openjk
#
################################################################################
# Version: Commits on Dec 01, 2026
OPENJK_VERSION = e0d2d8ed1901bd274dfff43bfd8ec293e069714b
OPENJK_SITE = $(call github,JACoders,OpenJK,$(OPENJK_VERSION))
OPENJK_LICENSE = GPL-2.0
OPENJK_DEPENDENCIES += jpeg libpng openal sdl2 zlib
OPENJK_EMULATOR_INFO = openjk.emulator.yml

OPENJK_SUPPORTS_IN_SOURCE_BUILD = NO

OPENJK_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
OPENJK_CONF_OPTS += -DCMAKE_INSTALL_PREFIX="/usr/bin"
#Single player
OPENJK_CONF_OPTS += -DBuildJK2SPEngine=ON
OPENJK_CONF_OPTS += -DBuildJK2SPGame=ON
OPENJK_CONF_OPTS += -DBuildJK2SPRdVanilla=ON
OPENJK_CONF_OPTS += -DBuildMPRend2=OFF
OPENJK_CONF_OPTS += -DBuildSPEngine=ON
OPENJK_CONF_OPTS += -DBuildSPGame=ON
OPENJK_CONF_OPTS += -DBuildSPRdVanilla=ON
#Multi player
OPENJK_CONF_OPTS += -DBuildMPCGame=OFF
OPENJK_CONF_OPTS += -DBuildMPDed=OFF
OPENJK_CONF_OPTS += -DBuildMPEngine=OFF
OPENJK_CONF_OPTS += -DBuildMPGame=OFF
OPENJK_CONF_OPTS += -DBuildMPRdVanilla=OFF
OPENJK_CONF_OPTS += -DBuildMPUI=OFF

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
OPENJK_DEPENDENCIES += libgl
endif

define OPENJK_EVMAPY
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(OPENJK_PKGDIR)/openjk.keys
endef

OPENJK_POST_INSTALL_TARGET_HOOKS += OPENJK_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
