################################################################################
#
# hid-tmff2
#
################################################################################
# Version: Commits on Dec 22, 2026
HID_TMFF2_VERSION = 936fa501ff5405bf4f40d816519ee324bf6022aa
HID_TMFF2_SITE = $(call github,Kimplul,hid-tmff2,$(HID_TMFF2_VERSION))
HID_TMFF2_LICENSE = GPL-3.0
HID_TMFF2_LICENSE_FILES = LICENSE

$(eval $(kernel-module))
$(eval $(generic-package))
