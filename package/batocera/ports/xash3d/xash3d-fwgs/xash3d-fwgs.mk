################################################################################
#
# xash3d-fwgs
#
################################################################################
# Version: Commits on Dec 08, 2026
XASH3D_FWGS_VERSION = 6889d58563b8c53ba141bcfc83eac42f778b438a
XASH3D_FWGS_SITE = https://github.com/FWGS/xash3d-fwgs.git
XASH3D_FWGS_SITE_METHOD = git
XASH3D_FWGS_GIT_SUBMODULES = yes
XASH3D_FWGS_LICENSE = GPL-3.0+
XASH3D_FWGS_DEPENDENCIES += bzip2 fontconfig freetype hlsdk-xash3d libogg libvorbis mpg123 opusfile zlib
XASH3D_FWGS_DEPENDENCIES += sdl2 sdl2_image sdl2_mixer sdl2_ttf
XASH3D_FWGS_EMULATOR_INFO = xash3d_fwgs.emulator.yml

XASH3D_FWGS_CONF_OPTS += --build-type=release
XASH3D_FWGS_CONF_OPTS += --enable-packaging
XASH3D_FWGS_CONF_OPTS += --sdl2=$(STAGING_DIR)/usr
XASH3D_FWGS_CONF_OPTS += --disable-menu-changegame

ifeq ($(BR2_ARCH_IS_64),y)
    XASH3D_FWGS_CONF_OPTS += --64bits
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
# Batocera - SBC prefer GLES
    ifneq ($(BR2_PACKAGE_LIBGLVND),y)
        XASH3D_FWGS_DEPENDENCIES += libgl
    endif
else
    ifeq ($(BR2_PACKAGE_HAS_LIBGLES),y)
        XASH3D_FWGS_DEPENDENCIES += libgles
        XASH3D_FWGS_CONF_OPTS += --disable-gl --enable-gl4es
        # gl4es is an optional submodule upstream, so fetch the commit it pins
        XASH3D_FWGS_GL4ES_VERSION = a025615bc79ac43ec911dced8fe5b8eb45a0b72d
        XASH3D_FWGS_EXTRA_DOWNLOADS = https://github.com/ptitSeb/gl4es/archive/$(XASH3D_FWGS_GL4ES_VERSION).tar.gz
        XASH3D_FWGS_POST_EXTRACT_HOOKS += XASH3D_FWGS_EXTRACT_GL4ES
    else
        XASH3D_FWGS_CONF_OPTS += --disable-gl
    endif
endif

define XASH3D_FWGS_EXTRACT_GL4ES
	mkdir -p $(@D)/3rdparty/gl4es/gl4es
	$(TAR) -xf $(XASH3D_FWGS_DL_DIR)/$(XASH3D_FWGS_GL4ES_VERSION).tar.gz --strip-components=1 -C $(@D)/3rdparty/gl4es/gl4es
endef

$(eval $(waf-package))
$(eval $(emulator-info-package))
