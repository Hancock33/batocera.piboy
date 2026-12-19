################################################################################
#
# libretro-clownmdemu
#
################################################################################
# Version: Commits on Dec 05, 2026
LIBRETRO_CLOWNMDEMU_VERSION = a4e557c73258e890fd94542d88c6249d8d98ed75
LIBRETRO_CLOWNMDEMU_SITE = https://github.com/Clownacy/clownmdemu-libretro.git
LIBRETRO_CLOWNMDEMU_SITE_METHOD = git
LIBRETRO_CLOWNMDEMU_GIT_SUBMODULES = YES
LIBRETRO_CLOWNMDEMU_LICENSE = AGPL-3.0
LIBRETRO_CLOWNMDEMU_EMULATOR_INFO = clownmdemu.libretro.core.yml

define LIBRETRO_CLOWNMDEMU_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D) \
		-f Makefile platform="unix" GIT_VERSION=" $(LIBRETRO_CLOWNMDEMU_VERSION)"
endef

define LIBRETRO_CLOWNMDEMU_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/clownmdemu_libretro.so $(TARGET_DIR)/usr/lib/libretro/clownmdemu_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
