################################################################################
#
# libretro-81
#
################################################################################
# Version: Commits on Dec 14, 2026
LIBRETRO_81_VERSION = 23d3c04f6b0ad608a70a6a958aa2164952a35444
LIBRETRO_81_SITE = $(call github,libretro,81-libretro,$(LIBRETRO_81_VERSION))
LIBRETRO_81_LICENSE = GPL-3.0
LIBRETRO_81_EMULATOR_INFO = 81.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2836),y)
LIBRETRO_81_PLATFORM = rpi2
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
LIBRETRO_81_PLATFORM = rpi3_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
LIBRETRO_81_PLATFORM = rpi4
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
LIBRETRO_81_PLATFORM = rpi5
else
LIBRETRO_81_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)
endif

define LIBRETRO_81_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile.libretro
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ -f Makefile platform="$(LIBRETRO_81_PLATFORM)"
endef

define LIBRETRO_81_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/evmapy
	$(INSTALL) -D $(@D)/81_libretro.so $(TARGET_DIR)/usr/lib/libretro/81_libretro.so
	$(INSTALL) -D -t $(TARGET_DIR)/usr/share/evmapy/ $(LIBRETRO_81_PKGDIR)/zx81.keys
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
