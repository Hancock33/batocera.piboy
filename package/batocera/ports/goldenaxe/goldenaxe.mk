################################################################################
#
# goldenaxe
#
################################################################################
# Version: Commits on Dec 30, 2026
GOLDENAXE_VERSION = v0.9.2-linux
GOLDENAXE_SITE = $(call github,Hancock33,Golden-Axe_Recomp_HD,$(GOLDENAXE_VERSION))
# The README says that no licence has been chosen for the code yet
GOLDENAXE_LICENSE = Unspecified
GOLDENAXE_REDISTRIBUTE = NO
GOLDENAXE_DEPENDENCIES = sdl2
GOLDENAXE_EMULATOR_INFO = goldenaxe.emulator.yml

GOLDENAXE_SUPPORTS_IN_SOURCE_BUILD = NO

GOLDENAXE_CONF_OPTS += -DCMAKE_REQUIRE_FIND_PACKAGE_OpenMP=ON

ifeq ($(BR2_PACKAGE_LLVM_OPENMP),y)
GOLDENAXE_DEPENDENCIES += llvm-openmp
endif

$(eval $(cmake-package))
$(eval $(emulator-info-package))
