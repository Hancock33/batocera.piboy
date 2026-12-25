################################################################################
#
# vcmi
#
################################################################################
# Version: Commits on Dec 24, 2026
VCMI_VERSION = 1.8.0
VCMI_BRANCH = develop
VCMI_SITE = https://github.com/vcmi/vcmi.git
VCMI_SITE_METHOD = git
VCMI_GIT_SUBMODULES = YES
VCMI_LICENSE = GPL-2.0+
VCMI_LICENSE_FILES = license.txt
VCMI_DEPENDENCIES = boost ffmpeg libpng libsquish minizip-zlib sdl3
VCMI_DEPENDENCIES += sdl3_image sdl3_mixer sdl3_ttf tbb zlib
VCMI_EMULATOR_INFO = vcmi.emulator.yml

VCMI_CONF_OPTS += -DENABLE_DISCORD=OFF
VCMI_CONF_OPTS += -DENABLE_EDITOR=OFF
VCMI_CONF_OPTS += -DENABLE_GITVERSION=OFF
VCMI_CONF_OPTS += -DENABLE_LAUNCHER=OFF
VCMI_CONF_OPTS += -DENABLE_MMAI=OFF
VCMI_CONF_OPTS += -DENABLE_SDL3=ON
VCMI_CONF_OPTS += -DTBB_ROOT=$(STAGING_DIR)/usr/lib/tbb

ifeq ($(BR2_PACKAGE_BATOCERA_LUAJIT),y)
VCMI_DEPENDENCIES += batocera-luajit
else
VCMI_DEPENDENCIES += lua
endif

define VCMI_EVMAPY
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(VCMI_PKGDIR)/vcmi.keys
endef

VCMI_POST_INSTALL_TARGET_HOOKS += VCMI_EVMAPY

$(eval $(cmake-package))
$(eval $(emulator-info-package))
