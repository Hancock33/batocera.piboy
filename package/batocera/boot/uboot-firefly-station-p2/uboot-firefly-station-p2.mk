################################################################################
#
# uboot-firefly-station-p2
#
################################################################################
# Version: Commits on May 30, 2026
UBOOT_FIREFLY_STATION_P2_VERSION = 1.0
UBOOT_FIREFLY_STATION_P2_LICENSE = GPL-2.0+
UBOOT_FIREFLY_STATION_P2_USE_GCC = YES

UBOOT_FIREFLY_STATION_P2_BOOT_SRC = idbloader.img uboot.img

$(eval $(boot-package))
