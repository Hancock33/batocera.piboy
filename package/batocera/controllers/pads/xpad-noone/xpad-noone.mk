################################################################################
#
# xpad-noone
#
################################################################################
# Version: Commits on Dec 28, 2026
XPAD_NOONE_VERSION = 89e50526fa1f3e4350388bbf1aa3f3a8c26099b4
XPAD_NOONE_SITE = $(call github,forkymcforkface,xpad-noone,$(XPAD_NOONE_VERSION))
XPAD_NOONE_LICENSE = GPL-2.0+
XPAD_NOONE_DEPENDENCIES = libusb
XPAD_NOONE_DEPENDENCIES += host-cabextract

$(eval $(kernel-module))
$(eval $(generic-package))
