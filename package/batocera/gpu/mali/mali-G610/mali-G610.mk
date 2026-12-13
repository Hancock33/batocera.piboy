################################################################################
#
# mali-G610
#
################################################################################
# Version: Commits on Nov 11, 2022
MALI_G610_VERSION = e7a4fc70448ca2f66b3df50cabe527916b42bdad
MALI_G610_SITE = $(call github,JeffyCN,mirrors,$(MALI_G610_VERSION))
MALI_G610_LICENSE = PROPRIETARY
MALI_G610_LICENSE_FILES = END_USER_LICENCE_AGREEMENT.txt
MALI_G610_DEPENDENCIES = libdrm
MALI_G610_DEPENDENCIES += host-patchelf

MALI_G610_INSTALL_STAGING = YES

MALI_G610_PROVIDES = libegl libgbm libgles libmali

MALI_G610_GPU = valhall-g610
MALI_G610_VER = g6p0
MALI_G610_PLATFORM = gbm
MALI_G610_MESA_HEADER_DIRS = KHR EGL GLES GLES2 GLES3
MALI_G610_ROCKCHIP_HEADER_DIRS = GBM
MALI_G610_CONF_OPTS += \
	-Dwith-overlay=false \
	-Dopencl-icd=false \
	-Dkhr-header=true \
	-Dgpu=$(MALI_G610_GPU) \
	-Dversion=$(MALI_G610_VER) \
	-Dplatform=$(subst $(eval) $(eval),-,$(MALI_G610_PLATFORM)) \
	-Dwrappers=auto \
	-Dhooks=true

$(eval $(meson-package))
