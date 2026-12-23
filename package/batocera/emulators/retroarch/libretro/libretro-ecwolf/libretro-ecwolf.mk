################################################################################
#
# libretro-ecwolf
#
################################################################################
# Version: Commits on Aug 20, 2026
LIBRETRO_ECWOLF_VERSION = 0cccd9a85d7ffa33fb695691a8a5db246606518c
LIBRETRO_ECWOLF_SITE = https://github.com/libretro/ecwolf
LIBRETRO_ECWOLF_SITE_METHOD = git
LIBRETRO_ECWOLF_GIT_SUBMODULES = YES
LIBRETRO_ECWOLF_LICENSE = Non-commercial
LIBRETRO_ECWOLF_DEPENDENCIES = flac
LIBRETRO_ECWOLF_EMULATOR_INFO = ecwolf.libretro.core.yml

LIBRETRO_ECWOLF_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)

LIBRETRO_ECWOLF_CONF_OPTS += -DFORCE_CROSSCOMPILE=ON
LIBRETRO_ECWOLF_CONF_OPTS += -DLIBRETRO=ON

define LIBRETRO_ECWOLF_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/src/libretro/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" GIT_VERSION="" HAVE_FLAC=1 \
	-C $(@D)/src/libretro/ -f Makefile platform="$(RETROARCH_LIBRETRO_PLATFORM)"
endef

define LIBRETRO_ECWOLF_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/src/libretro/ecwolf_libretro.so $(TARGET_DIR)/usr/lib/libretro/ecwolf_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
