################################################################################
#
# libretro-parallel-gx1
#
################################################################################
# Version: Commits on Dec 27, 2026
LIBRETRO_PARALLEL_GX1_VERSION = cb00cd9a5ed5810654310944711f29bcd6287882
LIBRETRO_PARALLEL_GX1_SITE = https://github.com/libretro/parallel-gx1.git
LIBRETRO_PARALLEL_GX1_SITE_METHOD = git
LIBRETRO_PARALLEL_GX1_GIT_SUBMODULES = YES
LIBRETRO_PARALLEL_GX1_LICENSE = GPL-2.0+
LIBRETRO_PARALLEL_GX1_LICENSE_FILES = COPYING
LIBRETRO_PARALLEL_GX1_DEPENDENCIES = host-clang host-mold
LIBRETRO_PARALLEL_GX1_EMULATOR_INFO = parallel_gx1.libretro.core.yml

LIBRETRO_PARALLEL_GX1_EXTRA_ARGS = LINK_STATIC_LIBCPLUSPLUS=0

# The Makefile drops the CFLAGS of the environment, and its -march stops the
# toolchain wrapper from adding our cpu: LTO is the one variable it appends to
# both the compiler and linker flags.
LIBRETRO_PARALLEL_GX1_EXTRA_ARGS += LTO="--sysroot=$(STAGING_DIR) -flto=thin -fuse-ld=mold $(call qstrip,$(BR2_TARGET_OPTIMIZATION))"

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
LIBRETRO_PARALLEL_GX1_EXTRA_ARGS += HAVE_VULKAN=1
else
LIBRETRO_PARALLEL_GX1_EXTRA_ARGS += HAVE_VULKAN=0
endif

define LIBRETRO_PARALLEL_GX1_BUILD_CMDS
	CCACHE_COMPILERCHECK="$(TARGET_CLANG_CCACHE_CHECK)" \
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CC="$(HOST_DIR)/bin/ccache $(TARGET_CLANG)" -C $(@D) \
		platform=unix $(LIBRETRO_PARALLEL_GX1_EXTRA_ARGS)
endef

define LIBRETRO_PARALLEL_GX1_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/parallel_gx1_libretro.so $(TARGET_DIR)/usr/lib/libretro/parallel_gx1_libretro.so
endef

# The core reads <system>/dolphin-emu/Sys, the same folder libretro-dolphin,
# so only install it when libretro-dolphin is not built.
ifeq ($(BR2_PACKAGE_LIBRETRO_DOLPHIN),)
define LIBRETRO_PARALLEL_GX1_SYS_FOLDER
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/datainit/bios/dolphin-emu/Sys/GameSettings
	cp -r $(@D)/Data/Sys/* $(TARGET_DIR)/usr/share/batocera/datainit/bios/dolphin-emu/Sys
	cp -pr $(DOLPHIN_EMU_PKGDIR)/ini/*.ini $(TARGET_DIR)/usr/share/batocera/datainit/bios/dolphin-emu/Sys/GameSettings
endef

LIBRETRO_PARALLEL_GX1_POST_INSTALL_TARGET_HOOKS += LIBRETRO_PARALLEL_GX1_SYS_FOLDER
endif

$(eval $(generic-package))
$(eval $(emulator-info-package))
