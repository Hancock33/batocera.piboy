################################################################################
#
# uboot-hugsun-x99
#
################################################################################
# Version: Commits on May 30, 2026
UBOOT_HUGSUN_X99_VERSION = 1.0
UBOOT_HUGSUN_X99_LICENSE = GPL-2.0+
UBOOT_HUGSUN_X99_USE_GCC = YES

UBOOT_HUGSUN_X99_BOOT_SRC = idbloader.bin uboot.img trust.bin

$(eval $(boot-package))
