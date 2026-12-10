################################################################################
#
# libretro-blastem
#
################################################################################
# Version: Commits on Dec 10, 2026
LIBRETRO_BLASTEM_VERSION = b910633a2564a167939891c1c66b8b8de0c6f22f
LIBRETRO_BLASTEM_SITE = $(call github,libretro,blastem,$(LIBRETRO_BLASTEM_VERSION))
LIBRETRO_BLASTEM_LICENSE = GPL-3.0
LIBRETRO_BLASTEM_DEPENDENCIES += retroarch
LIBRETRO_BLASTEM_EMULATOR_INFO = blastem.libretro.core.yml

LIBRETRO_BLASTEM_EXTRAOPTS = ""

ifeq ($(BR2_x86_64),y)
    LIBRETRO_BLASTEM_EXTRAOPTS = CPU=x86_64
else  ifeq ($(BR2_x86_i686),y)
    LIBRETRO_BLASTEM_EXTRAOPTS = CPU=i686
endif

define LIBRETRO_BLASTEM_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(SED) "s+CPU:=i686+CPU?=i686+g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D) libblastem.so $(LIBRETRO_BLASTEM_EXTRAOPTS)
endef

define LIBRETRO_BLASTEM_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/libblastem.so $(TARGET_DIR)/usr/lib/libretro/blastem_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
