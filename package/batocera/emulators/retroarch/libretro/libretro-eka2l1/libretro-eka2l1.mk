################################################################################
#
# libretro-eka2l1
#
################################################################################
# Version: Commits on Dec 21, 2026
LIBRETRO_EKA2L1_VERSION = f58b70f8d41f3d4ce67eca6007f3ba2154903cac
LIBRETRO_EKA2L1_SITE = https://github.com/WizzardSK/eka2l1-libretro.git
LIBRETRO_EKA2L1_SITE_METHOD = git
LIBRETRO_EKA2L1_GIT_SUBMODULES = YES
LIBRETRO_EKA2L1_LICENSE = GPL-3.0
LIBRETRO_EKA2L1_LICENSE_FILES = LICENSE
LIBRETRO_EKA2L1_EMULATOR_INFO = eka2l1.libretro.core.yml

LIBRETRO_EKA2L1_SUPPORTS_IN_SOURCE_BUILD = NO

LIBRETRO_EKA2L1_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
LIBRETRO_EKA2L1_CONF_OPTS += -DCI=ON
LIBRETRO_EKA2L1_CONF_OPTS += -DCMAKE_CXX_COMPILER=$(TARGET_CXX)
LIBRETRO_EKA2L1_CONF_OPTS += -DCMAKE_C_COMPILER=$(TARGET_CC)
LIBRETRO_EKA2L1_CONF_OPTS += -DEKA2L1_SCRIPTING_LUA=OFF

define LIBRETRO_EKA2L1_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/bin/eka2l1_libretro.so $(TARGET_DIR)/usr/lib/libretro/eka2l1_libretro.so
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/datainit/bios/eka2l1/firmware
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
