################################################################################
#
# uwe5622
#
################################################################################
# Version: Commits on Dec 09, 2026
UWE5622_VERSION = 42f2b31c8e10364213c3b284f87e8ae0fe70dd39
UWE5622_SITE = $(call github,armbian,uwe5622,$(UWE5622_VERSION))
UWE5622_LICENSE = GPL-2.0

UWE5622_MODULE_MAKE_OPTS = CONFIG_WLAN_UWE5622=m
UWE5622_MODULE_MAKE_OPTS += CONFIG_TTY_OVERY_SDIO=m
UWE5622_MODULE_MAKE_OPTS += CONFIG_AW_WIFI_DEVICE_UWE5622=y
UWE5622_MODULE_MAKE_OPTS += KCFLAGS=-DCONFIG_AW_BIND_VERIFY

$(eval $(kernel-module))
$(eval $(generic-package))
