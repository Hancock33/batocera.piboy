################################################################################
#
# slang-shaders
#
################################################################################
# Version: Commits on Dec 30, 2026
SLANG_SHADERS_VERSION = b928704cf8fc74e815509045270bcdbbfce24b29
SLANG_SHADERS_SITE = $(call github,libretro,slang-shaders,$(SLANG_SHADERS_VERSION))
SLANG_SHADERS_LICENSE = GPL

define SLANG_SHADERS_BUILD_CMDS
	CFLAGS="$(TARGET_CFLAGS)" \
	CXXFLAGS="$(TARGET_CXXFLAGS)" \
	$(MAKE) CXX="$(TARGET_CXX)" \
		CC="$(TARGET_CC)" -C $(@D)/ -f Makefile
endef

define SLANG_SHADERS_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/shaders
	$(MAKE) CXX="$(TARGET_CXX)" -C $(@D) \
		INSTALLDIR=$(TARGET_DIR)/usr/share/batocera/shaders install
endef

ifeq ($(BR2_PACKAGE_BATOCERA_SHADERS),y)
define SLANG_SHADERS_BATOCERA_SHADERS_SLANG
	# Some shaders got the .slan(g) variants moved
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/shaders/interpolation/shaders
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/shaders/scalehq
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/shaders/xbr
	cd $(TARGET_DIR)/usr/share/batocera/shaders/ && cp -f pixel-art-scaling/sharp-bilinear-simple.slangp ./interpolation/ && \
		cp -f pixel-art-scaling/shaders/sharp-bilinear-simple.slang ./interpolation/shaders/
	# slang equivalents of glsl-only presets used by the shader sets
	cp -f $(SLANG_SHADERS_PKGDIR)/presets/handheld/*.slangp $(TARGET_DIR)/usr/share/batocera/shaders/handheld/
	cp -f $(SLANG_SHADERS_PKGDIR)/presets/scalehq/*.slangp 	$(TARGET_DIR)/usr/share/batocera/shaders/scalehq/
	cp -f $(SLANG_SHADERS_PKGDIR)/presets/xbr/*.slangp $(TARGET_DIR)/usr/share/batocera/shaders/xbr/
endef
SLANG_SHADERS_POST_INSTALL_TARGET_HOOKS += SLANG_SHADERS_BATOCERA_SHADERS_SLANG
endif

$(eval $(generic-package))
