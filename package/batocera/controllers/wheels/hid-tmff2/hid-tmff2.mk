################################################################################
#
# hid-tmff2
#
################################################################################
# Version: Commits on Dec 22, 2026
HID_TMFF2_VERSION = 431d0b63e2b7bbd51251f07a5a65adb67b980564
HID_TMFF2_SITE = $(call github,Kimplul,hid-tmff2,$(HID_TMFF2_VERSION))
HID_TMFF2_LICENSE = GPL-3.0
HID_TMFF2_LICENSE_FILES = LICENSE

$(eval $(kernel-module))
$(eval $(generic-package))
