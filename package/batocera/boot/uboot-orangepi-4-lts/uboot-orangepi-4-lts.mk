################################################################################
#
# uboot-orangepi-4-lts
#
################################################################################
# Version: Commits on May 30, 2026
UBOOT_ORANGEPI_4_LTS_VERSION = 2022.04-armbian
UBOOT_ORANGEPI_4_LTS_LICENSE = GPL-2.0+
UBOOT_ORANGEPI_4_LTS_USE_GCC = YES

UBOOT_ORANGEPI_4_LTS_BOOT_SRC = idbloader.bin trust.bin uboot.img:u-boot.img

$(eval $(boot-package))
