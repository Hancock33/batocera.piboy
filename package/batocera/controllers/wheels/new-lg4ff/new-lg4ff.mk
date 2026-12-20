################################################################################
#
# new-lg4ff
#
################################################################################
# Version: Commits on May 28, 2025
NEW_LG4FF_VERSION = 2092db19f7b40854e0427a1b2e39eda9f8d0c3cd
NEW_LG4FF_SITE = $(call github,berarma,new-lg4ff,$(NEW_LG4FF_VERSION))
NEW_LG4FF_LICENSE = GPL-2.0
NEW_LG4FF_LICENSE_FILES = LICENSE

# requires CONFIG_HID_LOGITECH kernel modules
NEW_LG4FF_MODULE_MAKE_OPTS = CONFIG_USB_HID=y
NEW_LG4FF_MODULE_MAKE_OPTS += CONFIG_LEDS_CLASS=y
NEW_LG4FF_MODULE_MAKE_OPTS += CONFIG_LEDS_CLASS_MULTICOLOR=y
NEW_LG4FF_MODULE_MAKE_OPTS += CONFIG_HID_LOGITECH=m
NEW_LG4FF_MODULE_MAKE_OPTS += CONFIG_HID_LOGITECH_DJ=m
NEW_LG4FF_MODULE_MAKE_OPTS += CONFIG_HID_LOGITECH_HIDPP=m
NEW_LG4FF_MODULE_MAKE_OPTS += CONFIG_LOGITECH_FF=y

$(eval $(kernel-module))
$(eval $(generic-package))
