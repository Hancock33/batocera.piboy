################################################################################
#
# libretro-wasm4
#
################################################################################
# Version: Commits on Dec 26, 2026
LIBRETRO_WASM4_VERSION = 912008e790966f6302c95e352f465b602c5c6fd5
LIBRETRO_WASM4_SITE = https://github.com/aduros/wasm4
LIBRETRO_WASM4_SITE_METHOD = git
LIBRETRO_WASM4_GIT_SUBMODULES = YES
LIBRETRO_WASM4_LICENSE = ISC
LIBRETRO_WASM4_EMULATOR_INFO = wasm4.libretro.core.yml

LIBRETRO_WASM4_SUPPORTS_IN_SOURCE_BUILD = YES
LIBRETRO_WASM4_SUBDIR = runtimes/native

define LIBRETRO_WASM4_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/evmapy
	$(INSTALL) -D $(@D)/runtimes/native/wasm4_libretro.so $(TARGET_DIR)/usr/lib/libretro/wasm4_libretro.so
	cp -f $(LIBRETRO_WASM4_PKGDIR)/wasm4.keys $(TARGET_DIR)/usr/share/evmapy/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
