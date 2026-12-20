################################################################################
#
# libretro-opencdi
#
################################################################################
# Version: Commits on Dec 18, 2026
LIBRETRO_OPENCDI_VERSION = v0.4.6
LIBRETRO_OPENCDI_SITE = $(call github,sigsantilio,opencdi,$(LIBRETRO_OPENCDI_VERSION))
LIBRETRO_OPENCDI_LICENSE = MIT
LIBRETRO_OPENCDI_LICENSE_FILES = LICENSE
LIBRETRO_OPENCDI_DEPENDENCIES = host-rustc
LIBRETRO_OPENCDI_EMULATOR_INFO = opencdi.libretro.core.yml

LIBRETRO_OPENCDI_CARGO_BUILD_OPTS = -p opencdi-libretro

LIBRETRO_OPENCDI_CARGO_MODE = $(if $(BR2_ENABLE_DEBUG),debug,release)
LIBRETRO_OPENCDI_BIN_DIR = target/$(RUSTC_TARGET_NAME)/$(LIBRETRO_OPENCDI_CARGO_MODE)

define LIBRETRO_OPENCDI_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/$(LIBRETRO_OPENCDI_BIN_DIR)/libopencdi_libretro.so $(TARGET_DIR)/usr/lib/libretro/opencdi_libretro.so
	$(INSTALL) -D $(@D)/crates/opencdi-libretro/opencdi_libretro.info $(TARGET_DIR)/usr/share/libretro/info/opencdi_libretro.info
endef

$(eval $(cargo-package))
$(eval $(emulator-info-package))
