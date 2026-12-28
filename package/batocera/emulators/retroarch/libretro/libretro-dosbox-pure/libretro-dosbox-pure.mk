################################################################################
#
# libretro-dosbox-pure
#
################################################################################
# Version: Commits on Dec 18, 2026
LIBRETRO_DOSBOX_PURE_VERSION = 9f829672c0260b2cf0171a2fd2a297ae85a7dc51
LIBRETRO_DOSBOX_PURE_SITE = https://codeberg.org/schelling/dosbox-pure.git
LIBRETRO_DOSBOX_PURE_SITE_METHOD = git
LIBRETRO_DOSBOX_PURE_LICENSE = GPL-2.0
LIBRETRO_DOSBOX_PURE_EMULATOR_INFO = dosbox_pure.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2836),y)
LIBRETRO_DOSBOX_PURE_PLATFORM = rpi2
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
LIBRETRO_DOSBOX_PURE_PLATFORM = rpi3_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
LIBRETRO_DOSBOX_PURE_PLATFORM = rpi4
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
LIBRETRO_DOSBOX_PURE_PLATFORM = rpi5
else
LIBRETRO_DOSBOX_PURE_PLATFORM = unix
endif

define LIBRETRO_DOSBOX_PURE_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D) -f Makefile \
		platform=$(LIBRETRO_DOSBOX_PURE_PLATFORM)
endef

define LIBRETRO_DOSBOX_PURE_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/dosbox_pure_libretro.so $(TARGET_DIR)/usr/lib/libretro/dosbox_pure_libretro.so
	$(INSTALL) -D $(@D)/dosbox_pure_libretro.info $(TARGET_DIR)/usr/share/libretro/info/dosbox_pure_libretro.info
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
