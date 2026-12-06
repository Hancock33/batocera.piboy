################################################################################
#
# libretro-mrboom
#
################################################################################
# Version: Commits on Dec 03, 2026
LIBRETRO_MRBOOM_VERSION = 92d4edc59cfb2ee184c34bc7ebbe97eb3dbbefd2
LIBRETRO_MRBOOM_SITE = https://github.com/Javanaise/mrboom-libretro.git
LIBRETRO_MRBOOM_SITE_METHOD = git
LIBRETRO_MRBOOM_GIT_SUBMODULES = YES
LIBRETRO_MRBOOM_LICENSE = GPL-2.0
LIBRETRO_MRBOOM_DEPENDENCIES += retroarch
LIBRETRO_MRBOOM_EMULATOR_INFO = mrboom.libretro.core.yml

ifeq ($(BR2_ARM_FPU_NEON_VFPV4)$(BR2_ARM_FPU_NEON)$(BR2_ARM_FPU_NEON_FP_ARMV8),y)
LIBRETRO_MRBOOM_EXTRA_ARGS = HAVE_NEON=1
endif

define LIBRETRO_MRBOOM_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ -f Makefile platform=unix $(LIBRETRO_MRBOOM_EXTRA_ARGS) \
		GIT_VERSION="-$(shell echo $(LIBRETRO_MRBOOM_VERSION) | cut -c 1-7)"
endef

define LIBRETRO_MRBOOM_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/emulationstation/ports/mrboom
	$(INSTALL) -D $(@D)/mrboom_libretro.so $(TARGET_DIR)/usr/lib/libretro/mrboom_libretro.so
	cp -a  $(LIBRETRO_MRBOOM_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/mrboom/
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
