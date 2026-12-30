################################################################################
#
# goldenaxe
#
################################################################################
# Version: Commits on Dec 10, 2026
GOLDENAXE_VERSION = 840111e451f1dfe778acb95f18f8a4adcff28563
GOLDENAXE_SITE = $(call github,TheOmega-hash,Golden-Axe_Recomp_HD,$(GOLDENAXE_VERSION))
GOLDENAXE_LICENSE = Unspecified
GOLDENAXE_REDISTRIBUTE = NO
GOLDENAXE_DEPENDENCIES = sdl2
GOLDENAXE_EMULATOR_INFO = goldenaxe.emulator.yml

ifeq ($(BR2_PACKAGE_LLVM_OPENMP),y)
GOLDENAXE_DEPENDENCIES += llvm-openmp
endif

GOLDENAXE_CFLAGS = $(TARGET_CFLAGS) -std=gnu11 -fopenmp -fsigned-char

define GOLDENAXE_BUILD_CMDS
	cd $(@D) && $(TARGET_MAKE_ENV) $(TARGET_CC) $(GOLDENAXE_CFLAGS) \
		$$($(STAGING_DIR)/usr/bin/sdl2-config --cflags) \
		src/core/*.c src/decomp/*.c src/host/*.c -o goldenaxe \
		$(TARGET_LDFLAGS) $$($(STAGING_DIR)/usr/bin/sdl2-config --libs) -lm
endef

define GOLDENAXE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/goldenaxe $(TARGET_DIR)/usr/bin/goldenaxe
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
