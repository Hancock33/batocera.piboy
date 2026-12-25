################################################################################
#
# mali-G610
#
################################################################################
# Version: Commits on Nov 21, 2022
MALI_G610_VERSION = 309268f7a34ca0bba0ab94a0b09feb0191c77fb8
MALI_G610_BRANCH = libmali
MALI_G610_SITE = $(call github,JeffyCN,mirrors,$(MALI_G610_VERSION))
MALI_G610_LICENSE = PROPRIETARY
MALI_G610_LICENSE_FILES = END_USER_LICENCE_AGREEMENT.txt
MALI_G610_DEPENDENCIES = libdrm
MALI_G610_DEPENDENCIES += host-patchelf

# Keep this commit, the default branch is a kernel tree and the head of the
# libmali branch no longer has the g6p0 libraries

MALI_G610_INSTALL_STAGING = YES

MALI_G610_PROVIDES = libegl libgbm libgles libmali

MALI_G610_GPU = valhall-g610
MALI_G610_VER = g6p0
MALI_G610_PLATFORM = gbm
MALI_G610_MESA_HEADER_DIRS = KHR EGL GLES GLES2 GLES3
MALI_G610_ROCKCHIP_HEADER_DIRS = GBM
MALI_G610_CONF_OPTS += -Dgpu=$(MALI_G610_GPU)
MALI_G610_CONF_OPTS += -Dhooks=true
MALI_G610_CONF_OPTS += -Dkhr-header=true
MALI_G610_CONF_OPTS += -Dopencl-icd=false
MALI_G610_CONF_OPTS += -Dplatform=$(subst $(eval) $(eval),-,$(MALI_G610_PLATFORM))
MALI_G610_CONF_OPTS += -Dversion=$(MALI_G610_VER)
MALI_G610_CONF_OPTS += -Dwith-overlay=false
MALI_G610_CONF_OPTS += -Dwrappers=auto

$(eval $(meson-package))
