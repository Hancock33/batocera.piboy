################################################################################
#
# xpad-noone
#
################################################################################
# Version: Commits on Dec 18, 2026
XPAD_NOONE_VERSION = f5b82c75932dd99d5041e25b6de2a58d3cd2a076
XPAD_NOONE_SITE = $(call github,forkymcforkface,xpad-noone,$(XPAD_NOONE_VERSION))
XPAD_NOONE_LICENSE = GPL-2.0+
XPAD_NOONE_DEPENDENCIES = libusb
XPAD_NOONE_DEPENDENCIES += host-cabextract

$(eval $(kernel-module))
$(eval $(generic-package))
