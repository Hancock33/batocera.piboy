################################################################################
#
# libretro-parallel-dc
#
################################################################################
# Version: Commits on Dec 29, 2026
LIBRETRO_PARALLEL_DC_VERSION = 5695678b0cff81e62d272eee8d9e8c36645c08e1
LIBRETRO_PARALLEL_DC_SITE = $(call github,libretro,parallel-dc,$(LIBRETRO_PARALLEL_DC_VERSION))
LIBRETRO_PARALLEL_DC_LICENSE = GPL-2.0
LIBRETRO_PARALLEL_DC_LICENSE_FILES = LICENSE
LIBRETRO_PARALLEL_DC_EMULATOR_INFO = parallel_dc.libretro.core.yml

LIBRETRO_PARALLEL_DC_EXTRA_ARGS = ARCH="$(call qstrip,$(BR2_ARCH))"

ifeq ($(BR2_x86_64),y)
LIBRETRO_PARALLEL_DC_DEPENDENCIES += libgl
LIBRETRO_PARALLEL_DC_EXTRA_ARGS += FORCE_GLES=0
else
LIBRETRO_PARALLEL_DC_DEPENDENCIES += libgles
# The unix platform defaults to GL3, which needs functions GLES2 does not have
LIBRETRO_PARALLEL_DC_EXTRA_ARGS += FORCE_GLES=1 HAVE_GL2=1
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
LIBRETRO_PARALLEL_DC_EXTRA_ARGS += HAVE_VULKAN=1
else
LIBRETRO_PARALLEL_DC_EXTRA_ARGS += HAVE_VULKAN=0
endif

define LIBRETRO_PARALLEL_DC_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D) \
		platform="$(RETROARCH_LIBRETRO_PLATFORM)" $(LIBRETRO_PARALLEL_DC_EXTRA_ARGS)
endef

define LIBRETRO_PARALLEL_DC_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/parallel_dc_libretro.so $(TARGET_DIR)/usr/lib/libretro/parallel_dc_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
