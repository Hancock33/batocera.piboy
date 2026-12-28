################################################################################
#
# gamecon_gpio_rpi
#
################################################################################
# Version: Commits on Oct 09, 2024
GAMECON_GPIO_RPI_VERSION = v1.5
GAMECON_GPIO_RPI_SITE = $(call github,marqs85,gamecon_gpio_rpi,$(GAMECON_GPIO_RPI_VERSION))
GAMECON_GPIO_RPI_LICENSE = GPL-2.0+

define GAMECON_GPIO_RPI_FIX_EXTRACT
	mv $(@D)/gamecon_gpio_rpi/* $(@D)/
endef
GAMECON_GPIO_RPI_POST_EXTRACT_HOOKS += GAMECON_GPIO_RPI_FIX_EXTRACT

ifneq ($(BR2_cortex_a7)$(BR2_cortex_a53),)
# Needed because we can't pass cflags to cc
define GAMECON_GPIO_RPI_RPI2_HOOK
	$(SED) "s/BCM2708_PERI_BASE + 0x200000/BCM2708_PERI_BASE + 0x3F000000/g" $(@D)/gamecon_gpio_rpi.c
endef
GAMECON_GPIO_RPI_PRE_CONFIGURE_HOOKS += GAMECON_GPIO_RPI_RPI2_HOOK
endif

$(eval $(kernel-module))
$(eval $(generic-package))
