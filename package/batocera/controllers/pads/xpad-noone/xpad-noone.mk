################################################################################
#
# xpad-noone
#
################################################################################
# Version: Commits on Dec 18, 2026
XPAD_NOONE_VERSION = cce7da613df103f66a7438f0124499d535d35e2f
XPAD_NOONE_SITE = $(call github,forkymcforkface,xpad-noone,$(XPAD_NOONE_VERSION))
XPAD_NOONE_LICENSE = GPL-2.0+
XPAD_NOONE_DEPENDENCIES = libusb
XPAD_NOONE_DEPENDENCIES += host-cabextract

$(eval $(kernel-module))
$(eval $(generic-package))
