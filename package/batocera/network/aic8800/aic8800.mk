################################################################################
#
# aic8800
#
################################################################################
# Version: Commits on Dec 14, 2026
AIC8800_VERSION = 5.0+git20260123.5f7be68d-12
AIC8800_SITE = $(call github,radxa-pkg,aic8800,$(AIC8800_VERSION))
AIC8800_LICENSE = GPL-3.0
AIC8800_LICENSE_FILES = LICENSE

# set configs to be sure
AIC8800_MODULE_MAKE_OPTS += CONFIG_AIC_WLAN_SUPPORT=y
AIC8800_MODULE_MAKE_OPTS += CONFIG_AIC8800_WLAN_SUPPORT=m
AIC8800_MODULE_MAKE_OPTS += CONFIG_AIC8800_BTLPM_SUPPORT=m
AIC8800_MODULE_MAKE_OPTS += USER_EXTRA_CFLAGS="-DCONFIG_$(call qstrip,$(BR2_ENDIAN))_ENDIAN -Wno-error"

# the debian patches set the per-flavour firmware paths
ifeq ($(BR2_PACKAGE_AIC8800_SDIO),y)
AIC8800_MODULE_SUBDIRS = src/SDIO/driver_fw/driver/aic8800
endif

ifeq ($(BR2_PACKAGE_AIC8800_USB),y)
AIC8800_MODULE_SUBDIRS += src/USB/driver_fw/drivers/aic8800 src/USB/driver_fw/drivers/aic_btusb
endif

define AIC8800_DEBIAN_PATCHES
	@$(call MESSAGE,"Patching AIC8800 with debian patches")
	$(APPLY_PATCHES) $(@D) $(dir $(@D)/debian/patches/series)
endef

# Fix line ending issues
define AIC8800_CONVERT_LINE_ENDINGS
	find $(@D) -type f \( -name "*.c" -o -name "*.h" -o -name "*.patch" \) -exec $(SED) 's/\r$$//' {} +
endef
AIC8800_POST_EXTRACT_HOOKS += AIC8800_CONVERT_LINE_ENDINGS

AIC8800_POST_PATCH_HOOKS += AIC8800_DEBIAN_PATCHES

# both flavours build an aic8800_fdrv module and export the same symbols
ifeq ($(BR2_PACKAGE_AIC8800_SDIO)$(BR2_PACKAGE_AIC8800_USB),yy)
AIC8800_USB_SYMBOLS = aicwf_prealloc_txq_alloc btchr_external_write \
	get_adap_test get_fw_path get_testmode

define AIC8800_USB_RENAME
	$(SED) 's/^MODULE_NAME = aic8800_fdrv$$/MODULE_NAME = aic8800_fdrv_usb/' \
	    $(@D)/src/USB/driver_fw/drivers/aic8800/aic8800_fdrv/Makefile
	find $(@D)/src/USB/driver_fw/drivers -name '*.[ch]' -exec sed -i \
	    $(foreach s,$(AIC8800_USB_SYMBOLS),-e 's/\<$(s)\>/aicusb_$(s)/g') {} +
endef
AIC8800_POST_PATCH_HOOKS += AIC8800_USB_RENAME
endif

ifeq ($(BR2_PACKAGE_AIC8800_SDIO),y)
# the SDIO driver looks in a per-chip subdirectory
define AIC8800_FIRMWARE_ETC_SDIO
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO
	cp -rf $(@D)/src/SDIO/driver_fw/fw/aic8800/      $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/
	cp -rf $(@D)/src/SDIO/driver_fw/fw/aic8800D80/   $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/
	cp -rf $(@D)/src/SDIO/driver_fw/fw/aic8800D80N/  $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/
	cp -rf $(@D)/src/SDIO/driver_fw/fw/aic8800D80X2/ $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/
	cp -rf $(@D)/src/SDIO/driver_fw/fw/aic8800DC/    $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/
	# remove orangepi firmware duplication here...
	rm -rf $(TARGET_DIR)/lib/firmware/aic8800d80
endef
AIC8800_POST_INSTALL_TARGET_HOOKS += AIC8800_FIRMWARE_ETC_SDIO
endif
ifeq ($(BR2_PACKAGE_AIC8800_USB),y)
define AIC8800_FIRMWARE_ETC_USB
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/aic8800_fw/USB
	cp -rf $(@D)/src/USB/driver_fw/fw/aic8800/      $(TARGET_DIR)/lib/firmware/aic8800_fw/USB/
	cp -rf $(@D)/src/USB/driver_fw/fw/aic8800D80/   $(TARGET_DIR)/lib/firmware/aic8800_fw/USB/
	cp -rf $(@D)/src/USB/driver_fw/fw/aic8800D80X2/ $(TARGET_DIR)/lib/firmware/aic8800_fw/USB/
	cp -rf $(@D)/src/USB/driver_fw/fw/aic8800DC/    $(TARGET_DIR)/lib/firmware/aic8800_fw/USB/
endef
AIC8800_POST_INSTALL_TARGET_HOOKS += AIC8800_FIRMWARE_ETC_USB
endif

$(eval $(kernel-module))
$(eval $(generic-package))
