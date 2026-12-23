################################################################################
#
# db9_gpio_rpi
#
################################################################################
# Version: Commits on Oct 09, 2024
DB9_GPIO_RPI_VERSION = v1.3
DB9_GPIO_RPI_SITE = $(call github,marqs85,db9_gpio_rpi,$(DB9_GPIO_RPI_VERSION))
DB9_GPIO_RPI_LICENSE = GPL-2.0+

define DB9_GPIO_RPI_FIX_EXTRACT
	mv $(@D)/db9_gpio_rpi/* $(@D)/
endef
DB9_GPIO_RPI_POST_EXTRACT_HOOKS += DB9_GPIO_RPI_FIX_EXTRACT

ifneq ($(BR2_cortex_a7)$(BR2_cortex_a53),)
# Needed because we can't pass cflags to cc
define DB9_GPIO_RPI_RPI2_HOOK
	$(SED) "s/#define BCM2708_PERI_BASE 0x20000000/#define BCM2708_PERI_BASE 0x3F000000/g" $(@D)/db9_gpio_rpi.c
endef
DB9_GPIO_RPI_PRE_CONFIGURE_HOOKS += DB9_GPIO_RPI_RPI2_HOOK
endif

$(eval $(kernel-module))
$(eval $(generic-package))
