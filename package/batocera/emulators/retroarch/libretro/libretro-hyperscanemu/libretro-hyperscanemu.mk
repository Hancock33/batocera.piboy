################################################################################
#
# libretro-hyperscanemu
#
################################################################################
# Version: Commits on Dec 18, 2026
LIBRETRO_HYPERSCANEMU_VERSION = dff565d74e210d38d23fd9a514897638deca05dd
LIBRETRO_HYPERSCANEMU_SITE = $(call github,AloysHF,HyperScanEmu,$(LIBRETRO_HYPERSCANEMU_VERSION))
LIBRETRO_HYPERSCANEMU_LICENSE = BSD-3-Clause
LIBRETRO_HYPERSCANEMU_LICENSE_FILES = LICENSE
LIBRETRO_HYPERSCANEMU_DEPENDENCIES = host-rustc
LIBRETRO_HYPERSCANEMU_EMULATOR_INFO = hyperscanemu.libretro.core.yml

LIBRETRO_HYPERSCANEMU_CARGO_BUILD_OPTS = -p hyperscanemu-libretro

LIBRETRO_HYPERSCANEMU_CARGO_MODE = $(if $(BR2_ENABLE_DEBUG),debug,release)
LIBRETRO_HYPERSCANEMU_BIN_DIR = target/$(RUSTC_TARGET_NAME)/$(LIBRETRO_HYPERSCANEMU_CARGO_MODE)

define LIBRETRO_HYPERSCANEMU_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/$(LIBRETRO_HYPERSCANEMU_BIN_DIR)/libhyperscanemu.so $(TARGET_DIR)/usr/lib/libretro/hyperscanemu_libretro.so
	$(INSTALL) -D $(@D)/crates/hyperscanemu-libretro/hyperscanemu_libretro.info $(TARGET_DIR)/usr/share/libretro/info/hyperscanemu_libretro.info
endef

$(eval $(cargo-package))
$(eval $(emulator-info-package))
