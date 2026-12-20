################################################################################
#
# liblgpio
#
################################################################################
# Version: Commits on Feb 24, 2026
LIBLGPIO_VERSION = bcccd782eceedc5b278b3056ea81d5fbbb89c489
LIBLGPIO_SITE = $(call github,joan2937,lg,$(LIBLGPIO_VERSION))
LIBLGPIO_LICENSE = Unlicense
LIBLGPIO_LICENSE_FILES = UNLICENCE

LIBLGPIO_INSTALL_STAGING = YES

define LIBLGPIO_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) \
	CFLAGS="$(TARGET_CFLAGS) -std=gnu17" \
	CROSS_PREFIX="$(TARGET_CROSS)" \
	$(MAKE) CC="$(TARGET_CC)" STRIP="$(TARGET_STRIP)" -C $(@D) -f Makefile lib
endef

define LIBLGPIO_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 -t $(STAGING_DIR)/usr/include $(@D)/lgpio.h $(@D)/rgpio.h
	$(INSTALL) -d $(STAGING_DIR)/usr/lib
	cp -a $(@D)/lib*gpio.so* $(STAGING_DIR)/usr/lib/
endef

define LIBLGPIO_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/lib
	cp -a $(@D)/lib*gpio.so* $(TARGET_DIR)/usr/lib/
endef

$(eval $(generic-package))
