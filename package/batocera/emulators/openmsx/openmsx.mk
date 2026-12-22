################################################################################
#
# openmsx
#
################################################################################
# Version: Commits on Oct 28, 2026
OPENMSX_VERSION = RELEASE_22_0
OPENMSX_SITE = $(call github,openMSX,openMSX,$(OPENMSX_VERSION))
OPENMSX_LICENSE = GPL-2.0
OPENMSX_DEPENDENCIES = freetype libogg libpng libtheora libvorbis
OPENMSX_DEPENDENCIES += sdl2 sdl2_ttf tcl zlib
OPENMSX_EMULATOR_INFO = openmsx.emulator.yml

OPENMSX_CONF_ENV += $(TARGET_CONFIGURE_OPTS)
OPENMSX_CONF_ENV += OPENMSX_TARGET_CPU=$(BR2_ARCH)
OPENMSX_CONF_ENV += OPENMSX_TARGET_OS="linux"
OPENMSX_CONF_ENV += CXX="$(TARGET_CXX)"
OPENMSX_CONF_ENV += CC="$(TARGET_CC)"
OPENMSX_CONF_ENV += CC_FOR_BUILD="$(TARGET_CC)"
OPENMSX_CONF_ENV += GCC_FOR_BUILD="$(TARGET_CC)"
OPENMSX_CONF_ENV += CXX_FOR_BUILD="$(TARGET_CXX)"
OPENMSX_CONF_ENV += CROSS_COMPILE="$(STAGING_DIR)/usr/bin/"
OPENMSX_CONF_ENV += PREFIX="$(STAGING_DIR)"
OPENMSX_CONF_ENV += SYSROOT="$(STAGING_DIR)"
OPENMSX_CONF_ENV += PKG_CONFIG="$(STAGING_DIR)/usr/bin/pkg-config"
OPENMSX_CONF_ENV += PYTHON="$(HOST_DIR)/bin/python3"
OPENMSX_CONF_ENV += PATH="$(STAGING_DIR)/usr/bin:$(HOST_DIR)/bin:$(HOST_DIR)/sbin:$(PATH)"
OPENMSX_CONF_ENV += TCL_CONFIG="$(STAGING_DIR)/usr/lib"
OPENMSX_CONF_ENV += LD_FOR_BUILD="$(TARGET_CROSS)ld"

# additional config options
#linux
ifeq ($(BR2_PACKAGE_ALSA_LIB),y)
OPENMSX_CONF_OPTS += -Dalsamidi=enabled
OPENMSX_DEPENDENCIES += alsa-lib
else
OPENMSX_CONF_OPTS += -Dalsamidi=disabled
endif
#glrenderer
ifeq ($(BR2_PACKAGE_LIBGLEW)$(BR2_PACKAGE_LIBGLU),yy)
OPENMSX_CONF_OPTS += -Dglrenderer=enabled
OPENMSX_DEPENDENCIES += libglew libglu
else
OPENMSX_CONF_OPTS += -Dglrenderer=disabled
endif
#laserdisc
ifeq ($(BR2_PACKAGE_LIBOGG)$(BR2_PACKAGE_LIBTHEORA)$(BR2_PACKAGE_LIBVORBIS),yyy)
OPENMSX_CONF_OPTS += -Dlaserdisc=enabled
OPENMSX_DEPENDENCIES += libogg libtheora libvorbis
else
OPENMSX_CONF_OPTS += -Dlaserdisc=disabled
endif

#fix tclConfig.sh paths!
define OPENMSX_TCL_CONFIG_FIXUP
	rm -rf $(TARGET_DIR)/usr/share/openmsx
	cp $(STAGING_DIR)/usr/lib/tclConfig.sh $(STAGING_DIR)/usr/lib/tclConfig.sh.bak
	$(SED) "s@TCL_LIB_SPEC='-L/usr/lib -ltcl9.0'@TCL_LIB_SPEC='-L$(STAGING_DIR)/usr/lib -ltcl9.0'@" $(STAGING_DIR)/usr/lib/tclConfig.sh
	$(SED) "s@TCL_INCLUDE_SPEC='-I/usr/include'@TCL_INCLUDE_SPEC='-I$(STAGING_DIR)/usr/include'@" $(STAGING_DIR)/usr/lib/tclConfig.sh
endef

#change the appropriate directories & then compile & install.
define OPENMSX_BUILD_CMDS
	$(SED) 's@SYMLINK_FOR_BINARY:=true@SYMLINK_FOR_BINARY:=false@' $(@D)/build/custom.mk
	$(SED) 's@INSTALL_BASE:=/opt/openMSX@INSTALL_BASE:=$(TARGET_DIR)/usr/share/openmsx@' $(@D)/build/custom.mk
	echo 'INSTALL_DOC_DIR:=$(TARGET_DIR)/usr/share/doc/openmsx' >> $(@D)/build/custom.mk
	echo 'INSTALL_SHARE_DIR:=$(TARGET_DIR)/usr/share/openmsx' >> $(@D)/build/custom.mk
	echo 'INSTALL_BINARY_DIR:=$(TARGET_DIR)/usr/bin' >> $(@D)/build/custom.mk
	$(OPENMSX_CONF_ENV) $(MAKE) -C $(@D) install
endef

define OPENMSX_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(OPENMSX_PKGDIR)/*.keys
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/openmsx $(OPENMSX_PKGDIR)/settings.xml
endef

define OPENMSX_POST_INSTALL_CLEANUP
	if test -f $(STAGING_DIR)/usr/lib/tclConfig.sh.bak; then mv -f $(STAGING_DIR)/usr/lib/tclConfig.sh.bak $(STAGING_DIR)/usr/lib/tclConfig.sh; fi
endef

OPENMSX_PRE_CONFIGURE_HOOKS += OPENMSX_TCL_CONFIG_FIXUP

OPENMSX_POST_INSTALL_TARGET_HOOKS += OPENMSX_POST_INSTALL_CLEANUP

$(eval $(autotools-package))
$(eval $(emulator-info-package))
