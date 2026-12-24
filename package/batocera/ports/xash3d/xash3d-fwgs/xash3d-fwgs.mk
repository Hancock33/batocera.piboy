################################################################################
#
# xash3d-fwgs
#
################################################################################
# Version: Commits on Dec 23, 2026
XASH3D_FWGS_VERSION = 519608b769a895f5aa1a635c5a74ffda0761af2a
XASH3D_FWGS_SITE = https://github.com/FWGS/xash3d-fwgs.git
XASH3D_FWGS_SITE_METHOD = git
XASH3D_FWGS_GIT_SUBMODULES = YES
XASH3D_FWGS_LICENSE = GPL-3.0+
XASH3D_FWGS_DEPENDENCIES += bzip2 fontconfig freetype hlsdk-xash3d libogg libvorbis mpg123
XASH3D_FWGS_DEPENDENCIES += opus opusfile sdl2 sdl2_image sdl2_mixer sdl2_ttf zlib
XASH3D_FWGS_DEPENDENCIES += host-pkgconf
XASH3D_FWGS_EMULATOR_INFO = xash3d_fwgs.emulator.yml

XASH3D_FWGS_CONF_OPTS += --build-type=release
XASH3D_FWGS_CONF_OPTS += --disable-menu-changegame
XASH3D_FWGS_CONF_OPTS += --enable-packaging
XASH3D_FWGS_CONF_OPTS += --sdl2=$(STAGING_DIR)/usr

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
XASH3D_FWGS_CONF_OPTS += --disable-gl
XASH3D_FWGS_CONF_OPTS += --enable-gl4es
# gl4es is an optional submodule upstream, so fetch the commit it pins
XASH3D_FWGS_GL4ES_VERSION = a025615bc79ac43ec911dced8fe5b8eb45a0b72d
XASH3D_FWGS_EXTRA_DOWNLOADS = https://github.com/ptitSeb/gl4es/archive/$(XASH3D_FWGS_GL4ES_VERSION).tar.gz
XASH3D_FWGS_POST_EXTRACT_HOOKS += XASH3D_FWGS_EXTRACT_GL4ES
else
XASH3D_FWGS_CONF_OPTS += --disable-gl
endif
endif

define XASH3D_FWGS_EXTRACT_GL4ES
	$(INSTALL) -d $(@D)/3rdparty/gl4es/gl4es
	$(TAR) -xf $(XASH3D_FWGS_DL_DIR)/$(XASH3D_FWGS_GL4ES_VERSION).tar.gz --strip-components=1 -C $(@D)/3rdparty/gl4es/gl4es
endef

$(eval $(waf-package))
$(eval $(emulator-info-package))
