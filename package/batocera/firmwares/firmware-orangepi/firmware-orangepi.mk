################################################################################
#
# firmware-orangepi
#
################################################################################
# Version: Commits on Sept 28, 2026
FIRMWARE_ORANGEPI_VERSION = dc163b0ed2e0272d9ee31977a0e0a04884f0ae61
FIRMWARE_ORANGEPI_SITE = $(call github,orangepi-xunlong,firmware,$(FIRMWARE_ORANGEPI_VERSION))
FIRMWARE_ORANGEPI_LICENSE = PROPRIETARY

define FIRMWARE_ORANGEPI_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware
	rsync -au --checksum $(@D)/ $(TARGET_DIR)/lib/firmware/
	# symlinks for compatibility
	ln -sf /lib/firmware/fw_syn43711a0_sdio.bin $(TARGET_DIR)/lib/firmware/ap6275p/fw_syn43711a0_sdio.bin
	ln -sf /lib/firmware/nvram_ap6611s.txt      $(TARGET_DIR)/lib/firmware/ap6275p/nvram_ap6611s.txt
	ln -sf /lib/firmware/clm_syn43711a0.blob    $(TARGET_DIR)/lib/firmware/ap6275p/clm_syn43711a0.blob
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/uwe5622
	ln -sf /lib/firmware/wcnmodem.bin           $(TARGET_DIR)/lib/firmware/uwe5622/wcnmodem.bin
	ln -sf /lib/firmware/wifi_2355b001_1ant.ini $(TARGET_DIR)/lib/firmware/uwe5622/wifi_2355b001_1ant.ini
endef

$(eval $(generic-package))
