################################################################################
#
# libretro-mrboom
#
################################################################################
# Version: Commits on Dec 03, 2026
LIBRETRO_MRBOOM_VERSION = 92d4edc59cfb2ee184c34bc7ebbe97eb3dbbefd2
LIBRETRO_MRBOOM_SITE = $(call github,Javanaise,mrboom-libretro,$(LIBRETRO_MRBOOM_VERSION))
LIBRETRO_MRBOOM_LICENSE = GPL-2.0
LIBRETRO_MRBOOM_EMULATOR_INFO = mrboom.libretro.core.yml

# The git history is huge, so fetch the tarball and the libretro-common submodule separately
# Update this commit to match the libretro-common submodule on version bumps
LIBRETRO_MRBOOM_LIBRETRO_COMMON_VERSION = 737806765a4aca9255de9a4854e4257b5ffa0fe4
LIBRETRO_MRBOOM_LIBRETRO_COMMON_SOURCE = libretro-common-$(LIBRETRO_MRBOOM_LIBRETRO_COMMON_VERSION).tar.gz
LIBRETRO_MRBOOM_EXTRA_DOWNLOADS = $(call github,libretro,libretro-common,$(LIBRETRO_MRBOOM_LIBRETRO_COMMON_VERSION))/$(LIBRETRO_MRBOOM_LIBRETRO_COMMON_SOURCE)

ifeq ($(BR2_ARM_FPU_NEON_VFPV4)$(BR2_ARM_FPU_NEON)$(BR2_ARM_FPU_NEON_FP_ARMV8),y)
LIBRETRO_MRBOOM_EXTRA_ARGS = HAVE_NEON=1
endif

define LIBRETRO_MRBOOM_EXTRACT_LIBRETRO_COMMON
	$(INSTALL) -d $(@D)/libretro-common
	$(TAR) -xzf $(LIBRETRO_MRBOOM_DL_DIR)/$(LIBRETRO_MRBOOM_LIBRETRO_COMMON_SOURCE) -C $(@D)/libretro-common --strip-components=1
endef
LIBRETRO_MRBOOM_POST_EXTRACT_HOOKS += LIBRETRO_MRBOOM_EXTRACT_LIBRETRO_COMMON

define LIBRETRO_MRBOOM_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ -f Makefile platform=unix $(LIBRETRO_MRBOOM_EXTRA_ARGS) \
		GIT_VERSION="-$(shell echo $(LIBRETRO_MRBOOM_VERSION) | cut -c 1-7)"
endef

define LIBRETRO_MRBOOM_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation/ports/mrboom
	$(INSTALL) -D $(@D)/mrboom_libretro.so $(TARGET_DIR)/usr/lib/libretro/mrboom_libretro.so
	cp -a  $(LIBRETRO_MRBOOM_PKGDIR)/media/* $(TARGET_DIR)/usr/share/emulationstation/ports/mrboom/
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
