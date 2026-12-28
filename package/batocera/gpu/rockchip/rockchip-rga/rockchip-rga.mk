################################################################################
#
# rockchip-rga
#
################################################################################
# Version: Commits on Nov 13, 2026
ROCKCHIP_RGA_VERSION = 20e4758717b17edef8e5002cfa701fd0397fd150
ROCKCHIP_RGA_BRANCH = linux-rga-multi
ROCKCHIP_RGA_SITE = $(call github,JeffyCN,mirrors,$(ROCKCHIP_RGA_VERSION))

# RK3326 needs the older rockchip-rga for its 4.4 kernel
ifeq ($(BR2_PACKAGE_HOST_LINUX_HEADERS_CUSTOM_4_4),y)
# Version: Commits on Aug 05, 2021
ROCKCHIP_RGA_VERSION = df26244eb0c3991df319d4276ab80e8c0bf91f64
ROCKCHIP_RGA_SITE = https://github.com/batocera-linux/rockchip-packages/releases/download/20220303
endif

ROCKCHIP_RGA_LICENSE = Apache-2.0
ROCKCHIP_RGA_LICENSE_FILES = COPYING
ROCKCHIP_RGA_DEPENDENCIES = libdrm

ROCKCHIP_RGA_INSTALL_STAGING = YES

$(eval $(meson-package))
