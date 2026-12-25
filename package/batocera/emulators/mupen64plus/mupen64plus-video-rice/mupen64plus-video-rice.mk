################################################################################
#
# mupen64plus-video-rice
#
################################################################################
# Version: Commits on Dec 09, 2026
MUPEN64PLUS_VIDEO_RICE_VERSION = d59b63b2edf8a6946ec47be645ad62a75ad7b3aa
MUPEN64PLUS_VIDEO_RICE_SITE = $(call github,mupen64plus,mupen64plus-video-rice,$(MUPEN64PLUS_VIDEO_RICE_VERSION))
MUPEN64PLUS_VIDEO_RICE_LICENSE = GPL-2.0
MUPEN64PLUS_VIDEO_RICE_DEPENDENCIES = libpng mupen64plus-core sdl2
MUPEN64PLUS_VIDEO_RICE_DEPENDENCIES += host-pkgconf

MUPEN64PLUS_VIDEO_RICE_INSTALL_STAGING = YES

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
MUPEN64PLUS_VIDEO_RICE_DEPENDENCIES += libgl
endif

define MUPEN64PLUS_VIDEO_RICE_BUILD_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" \
		CROSS_COMPILE="$(STAGING_DIR)/usr/bin/" \
		PREFIX="$(STAGING_DIR)/usr" \
		PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
		HOST_CPU="$(MUPEN64PLUS_CORE_HOST_CPU)" \
		APIDIR="$(STAGING_DIR)/usr/include/mupen64plus" \
		GL_CFLAGS="$(MUPEN64PLUS_CORE_GL_CFLAGS)" \
		GL_LDLIBS="$(MUPEN64PLUS_CORE_GL_LDLIBS)" \
		-C $(@D)/projects/unix all $(MUPEN64PLUS_CORE_PARAMS) OPTFLAGS="$(TARGET_CXXFLAGS)"
endef

define MUPEN64PLUS_VIDEO_RICE_INSTALL_TARGET_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" \
		CROSS_COMPILE="$(STAGING_DIR)/usr/bin/" \
		PREFIX="$(TARGET_DIR)/usr/" \
		PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
		HOST_CPU="$(MUPEN64PLUS_CORE_HOST_CPU)" \
		APIDIR="$(STAGING_DIR)/usr/include/mupen64plus" \
		GL_CFLAGS="$(MUPEN64PLUS_CORE_GL_CFLAGS)" \
		GL_LDLIBS="$(MUPEN64PLUS_CORE_GL_LDLIBS)" \
		INSTALL="/usr/bin/install" \
		INSTALL_STRIP_FLAG="" \
		-C $(@D)/projects/unix all $(MUPEN64PLUS_CORE_PARAMS) OPTFLAGS="$(TARGET_CXXFLAGS)" install
endef

define MUPEN64PLUS_VIDEO_RICE_CROSS_FIXUP
	$(SED) 's|/opt/vc/include|$(STAGING_DIR)/usr/include|g' $(@D)/projects/unix/Makefile
	$(SED) 's|/opt/vc/lib|$(STAGING_DIR)/usr/lib|g' $(@D)/projects/unix/Makefile
endef

MUPEN64PLUS_VIDEO_RICE_PRE_CONFIGURE_HOOKS += MUPEN64PLUS_VIDEO_RICE_CROSS_FIXUP

$(eval $(generic-package))
