################################################################################
#
# libretro-tic80
#
################################################################################
# Version: Commits on Dec 13, 2026
LIBRETRO_TIC80_VERSION = 3f80fb39cdb07e1d4d71ec631edae0b6dc94dd21
LIBRETRO_TIC80_SITE = https://github.com/nesbox/TIC-80.git
LIBRETRO_TIC80_SITE_METHOD = git
LIBRETRO_TIC80_GIT_SUBMODULES = YES
LIBRETRO_TIC80_LICENSE = MIT
LIBRETRO_TIC80_LICENSE_FILES = LICENSE
LIBRETRO_TIC80_EMULATOR_INFO = tic80.libretro.core.yml

LIBRETRO_TIC80_SUPPORTS_IN_SOURCE_BUILD = NO

LIBRETRO_TIC80_CONF_OPTS += -DBUILD_LIBRETRO=ON
LIBRETRO_TIC80_CONF_OPTS += -DBUILD_SDL=OFF
LIBRETRO_TIC80_CONF_OPTS += -DBUILD_SOKOL=OFF
LIBRETRO_TIC80_CONF_OPTS += -DBUILD_STATIC=ON
LIBRETRO_TIC80_CONF_OPTS += -DBUILD_WITH_ALL=ON
LIBRETRO_TIC80_CONF_OPTS += -DBUILD_WITH_GRAVITY=OFF
LIBRETRO_TIC80_CONF_OPTS += -DBUILD_WITH_RUBY=OFF
LIBRETRO_TIC80_CONF_OPTS += -DPREFER_SYSTEM_LIBRARIES=OFF

ifeq ($(BR2_CMAKE_USE_CLANG),y)
define LIBRETRO_TIC80_USE_THINLTO
	$(SED) 's/"-flto \$${/"-flto=thin $${/' $(@D)/CMakeLists.txt
endef
LIBRETRO_TIC80_POST_PATCH_HOOKS += LIBRETRO_TIC80_USE_THINLTO
endif

define LIBRETRO_TIC80_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/bin/tic80_libretro.so $(TARGET_DIR)/usr/lib/libretro/tic80_libretro.so
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
