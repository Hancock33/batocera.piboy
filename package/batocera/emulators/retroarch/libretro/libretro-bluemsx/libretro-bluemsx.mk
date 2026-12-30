################################################################################
#
# libretro-bluemsx
#
################################################################################
# Version: Commits on Nov 25, 2026
LIBRETRO_BLUEMSX_VERSION = 75de53a3c851e1e951f09add6b59314cdf06b46b
LIBRETRO_BLUEMSX_SITE = $(call github,libretro,blueMSX-libretro,$(LIBRETRO_BLUEMSX_VERSION))
LIBRETRO_BLUEMSX_LICENSE = GPL-2.0
LIBRETRO_BLUEMSX_EMULATOR_INFO = bluemsx.libretro.core.yml

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2836),y)
LIBRETRO_BLUEMSX_PLATFORM = rpi2
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
LIBRETRO_BLUEMSX_PLATFORM = rpi3_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
LIBRETRO_BLUEMSX_PLATFORM = rpi4_64
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
LIBRETRO_BLUEMSX_PLATFORM = rpi5_64
else
LIBRETRO_BLUEMSX_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)
endif

# The device callbacks take a typed pointer instead of void *. gcc allows this
# with -std=gnu89, but it is an error with clang, even with -w.
LIBRETRO_BLUEMSX_CC_FLAGS = -Wno-incompatible-pointer-types

define LIBRETRO_BLUEMSX_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile.libretro
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC) $(LIBRETRO_BLUEMSX_CC_FLAGS)" -C $(@D) -f Makefile.libretro platform="$(LIBRETRO_BLUEMSX_PLATFORM)" \
		GIT_VERSION="-$(shell echo $(LIBRETRO_BLUEMSX_VERSION) | cut -c 1-7)"
endef

define LIBRETRO_BLUEMSX_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/bluemsx_libretro.so $(TARGET_DIR)/usr/lib/libretro/bluemsx_libretro.so
	#bios
	$(INSTALL) -d                      $(TARGET_DIR)/usr/share/batocera/datainit/bios/bluemsx
	cp -pr $(@D)/system/bluemsx/* $(TARGET_DIR)/usr/share/batocera/datainit/bios
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
