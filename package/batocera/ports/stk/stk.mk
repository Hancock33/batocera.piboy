################################################################################
#
# stk
#
################################################################################
# Version: Commits on Oct 20, 2025
STK_VERSION = 1.5
STK_SOURCE = SuperTuxKart-$(STK_VERSION)-src.tar.gz
STK_SITE = https://github.com/supertuxkart/stk-code/releases/download/$(STK_VERSION)
STK_LICENSE = GPL-2.0
STK_DEPENDENCIES = freetype harfbuzz jpeg libcurl libogg libpng libsquish libvorbis
STK_DEPENDENCIES += openal openssl sdl2 shaderc sqlite zlib
STK_DEPENDENCIES += host-pkgconf
STK_EMULATOR_INFO = stk.emulator.yml

STK_SUPPORTS_IN_SOURCE_BUILD = NO

STK_CONF_OPTS += -DBUILD_RECORDER=0
STK_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
STK_CONF_OPTS += -DCHECK_ASSETS=OFF
STK_CONF_OPTS += -DUSE_GLES2=ON
STK_CONF_OPTS += -DUSE_WIIUSE=OFF

define STK_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 $(@D)/buildroot-build/bin/supertuxkart -D $(TARGET_DIR)/usr/bin/supertuxkart
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
