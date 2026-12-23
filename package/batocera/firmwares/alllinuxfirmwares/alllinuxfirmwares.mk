################################################################################
#
# alllinuxfirmwares
#
################################################################################
# Version: Commits on Nov 24, 2026
ALLLINUXFIRMWARES_VERSION = 20261124
ALLLINUXFIRMWARES_SOURCE = linux-firmware-$(ALLLINUXFIRMWARES_VERSION).tar.gz
ALLLINUXFIRMWARES_SITE = https://www.kernel.org/pub/linux/kernel/firmware
ALLLINUXFIRMWARES_LICENSE = PROPRIETARY
ALLLINUXFIRMWARES_LICENSE_FILES = WHENCE

ifeq ($(BR2_PACKAGE_FIRMWARE_ARMBIAN),y)
ALLLINUXFIRMWARES_DEPENDENCIES += firmware-armbian
endif

ifeq ($(BR2_PACKAGE_FIRMWARE_ORANGEPI),y)
ALLLINUXFIRMWARES_DEPENDENCIES += firmware-orangepi
endif

# Massive blobs for 40Gb/100Gb SmartNICs and mainframes, not required on Batocera
ALLLINUXFIRMWARES_REMOVE_DIRS = \
	$(@D)/bnx2* \
	$(@D)/cavium \
	$(@D)/cxgb4 \
	$(@D)/dpaa2 \
	$(@D)/liquidio \
	$(@D)/mellanox \
	$(@D)/mrvl/prestera \
	$(@D)/myri* \
	$(@D)/netronome \
	$(@D)/nfp \
	$(@D)/pensando \
	$(@D)/phanfw.bin \
	$(@D)/qcom \
	$(@D)/qed \
	$(@D)/ql2* \
	$(@D)/qlogic \
	$(@D)/s5p-mfc* \
	$(@D)/ti-keystone \
	$(@D)/ti-connectivity \
	$(@D)/ueagle-atm \
	$(@D)/LICENCE* \
	$(@D)/LICENSE*

# Strictly ARM/mobile SoC components, not needed on x86_64
ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
ALLLINUXFIRMWARES_REMOVE_DIRS += \
	$(@D)/airoha \
	$(@D)/amlogic \
	$(@D)/amphion \
	$(@D)/apple \
	$(@D)/arm \
	$(@D)/cadence \
	$(@D)/cis \
	$(@D)/cnm \
	$(@D)/dsp56k \
	$(@D)/imx \
	$(@D)/inside-secure \
	$(@D)/ixp4xx \
	$(@D)/meson \
	$(@D)/microchip \
	$(@D)/nvidia/tegra \
	$(@D)/nxp \
	$(@D)/powervr \
	$(@D)/rockchip \
	$(@D)/starfive \
	$(@D)/s5p-* \
	$(@D)/sun \
	$(@D)/sunxi \
	$(@D)/sxg \
	$(@D)/ti \
	$(@D)/v3d \
	$(@D)/vc4 \
	$(@D)/vicam

# SoC wifi, cameras, NPU, server NICs and Instinct GPUs
ALLLINUXFIRMWARES_REMOVE_DIRS += \
	$(@D)/ath10k/QCA4019 $(@D)/ath10k/WCN3990 $(@D)/ath11k/IPQ* \
	$(@D)/ath11k/WCN6750 $(@D)/ath12k/IPQ* $(@D)/mediatek/mt798* \
	$(@D)/intel/ice $(@D)/intel/ipu $(@D)/intel/qat \
	$(@D)/intel/vpu $(@D)/intel/vsc \
	$(@D)/amdgpu/aldebaran_* $(@D)/amdgpu/arcturus_* \
	$(@D)/amdgpu/gc_9_4_[34]_* $(@D)/amdgpu/gc_9_5_0_* \
	$(@D)/amdgpu/psp_13_0_6_* $(@D)/amdgpu/psp_13_0_1[24]_* \
	$(@D)/amdgpu/sdma_4_4_[245].bin $(@D)/amdgpu/vcn_4_0_3.bin \
	$(@D)/amdgpu/vcn_5_0_1.bin

# access point wifi chips
ALLLINUXFIRMWARES_REMOVE_DIRS += \
	$(@D)/ath12k/QCN* $(@D)/mediatek/mt7996

# nouveau GSP firmware (GTX 16, RTX 20 and later), the nvidia driver ships its own
ALLLINUXFIRMWARES_REMOVE_DIRS += $(@D)/nvidia/*/gsp
endif

# Strictly ARM/RISC-V SoC components, keeping all Wi-Fi/BT
ifeq ($(BR2_arm)$(BR2_aarch64),y)
ALLLINUXFIRMWARES_REMOVE_DIRS += \
	$(@D)/*-fw-usb-*.sbcf \
	$(@D)/3com \
	$(@D)/acenic \
	$(@D)/adaptec \
	$(@D)/advansys \
	$(@D)/amd-ucode \
	$(@D)/amd* \
	$(@D)/apple \
	$(@D)/ath10k \
	$(@D)/ath11k \
	$(@D)/ath12k \
	$(@D)/c*.bin \
	$(@D)/cis \
	$(@D)/dell \
	$(@D)/dsp56k \
	$(@D)/HP \
	$(@D)/i915 \
	$(@D)/intel \
	$(@D)/iwlwifi* \
	$(@D)/LENOVO \
	$(@D)/matrox \
	$(@D)/nvidia \
	$(@D)/q*.bin \
	$(@D)/qat_* \
	$(@D)/radeon \
	$(@D)/xe \
	$(@D)/yamaha

# Other ARM SoC vendors, pruned unless building a specific ARM target
ifneq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3562)$(BR2_PACKAGE_BATOCERA_TARGET_RK3588)$(BR2_PACKAGE_BATOCERA_TARGET_AMLOGIC_ANY),y)
ALLLINUXFIRMWARES_REMOVE_DIRS += \
	$(@D)/rockchip $(@D)/amlogic $(@D)/meson $(@D)/sunxi \
	$(@D)/nxp $(@D)/imx $(@D)/starfive $(@D)/powervr \
	$(@D)/airoha $(@D)/amphion $(@D)/cadence $(@D)/ar3k
endif
endif

# The rpi package ships Broadcom firmware too, so remove ours when it is present
ifeq ($(BR2_PACKAGE_EXTRALINUXFIRMWARES),y)
ALLLINUXFIRMWARES_REMOVE_DIRS += $(@D)/brcm
endif

# Keep the newer firmware and matching clm_blob from the rpi package
ifeq ($(BR2_PACKAGE_BRCMFMAC_SDIO_FIRMWARE_RPI),y)
ALLLINUXFIRMWARES_REMOVE_DIRS += $(@D)/cypress/cyfmac43430-sdio.* $(@D)/cypress/cyfmac43455-sdio.*
endif

# Remove amlogic firmware if not building an Amlogic board
ifneq ($(BR2_PACKAGE_BATOCERA_TARGET_AMLOGIC_ANY),y)
ALLLINUXFIRMWARES_REMOVE_DIRS += $(@D)/amlogic
endif

define ALLLINUXFIRMWARES_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware

	# Exclude defined directories
	rm -rf $(ALLLINUXFIRMWARES_REMOVE_DIRS)

	# iwlwifi loads only the newest API it supports, keep one spare
	$(ALLLINUXFIRMWARES_PKGDIR)/prune-iwlwifi.sh $(@D) $(LINUX_DIR)

	# RK3588 specific: Keep only Bluetooth 'ibt-*' and iwlwifi from the Intel folder
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_RK3588)" = "y" ]; then \
		find $(@D)/intel -type f ! -name 'ibt-*' ! -path '*/iwlwifi/*' -delete; \
	fi

	# iwlwifi loads only the newest API it supports, keep one spare for a lagging kernel
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY)" = "y" ]; then \
		cd $(@D)/intel/iwlwifi && \
		for f in *.ucode; do \
			v=$${f##*-}; v=$${v%.ucode}; \
			case $$v in c*) v=$$((100000 + $${v#c})) ;; esac; \
			echo "$${f%-*} $$v $$f"; \
		done | sort -k1,1 -k2,2nr | awk 'n[$$1]++ >= 2 { print $$3 }' | xargs -r rm -f; \
	fi

	# -n is mandatory while some other packages provides firmwares too
	# this is not ideal, but i don't know how to tell to buildroot to install this package first
	# (and not worry about all packages installing firmwares)
	rsync -au --checksum $(@D)/ $(TARGET_DIR)/lib/firmware/

	# Logic for X86_64: Prune ARM blobs inside folders used by both
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY)" = "y" ]; then \
		rm -rf $(TARGET_DIR)/lib/firmware/mediatek/mt81*; \
		rm -rf $(TARGET_DIR)/lib/firmware/mediatek/sof*; \
		rm -rf $(TARGET_DIR)/lib/firmware/mrvl/cpt*; \
		rm -f $(TARGET_DIR)/lib/firmware/a300_*.fw; \
		rm -f $(TARGET_DIR)/lib/firmware/*.inp; \
		rm -f $(TARGET_DIR)/lib/firmware/lt9611uxc_fw.bin; \
	fi

	# Logic for X86_64: Prune firmware whose driver is not built
	# (Intel sensor hub, AMD NPU, Morse Micro wifi, Neterion 10GbE, RTL8922D)
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY)" = "y" ]; then \
		rm -rf $(TARGET_DIR)/lib/firmware/dell/ish; \
		rm -rf $(TARGET_DIR)/lib/firmware/HP/ish; \
		rm -rf $(TARGET_DIR)/lib/firmware/intel/ish; \
		rm -rf $(TARGET_DIR)/lib/firmware/LENOVO/ish; \
		rm -rf $(TARGET_DIR)/lib/firmware/amdnpu; \
		rm -rf $(TARGET_DIR)/lib/firmware/morsemicro; \
		rm -rf $(TARGET_DIR)/lib/firmware/vxge; \
		rm -f $(TARGET_DIR)/lib/firmware/rtw89/rtw8922d*; \
	fi

	# Logic for ARM SM8250: Keep only necessary firmware folders
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_SM8250)" = "y" ]; then \
		find $(TARGET_DIR)/lib/firmware/qcom -maxdepth 1 -mindepth 1 -type d \
			! -name "sm8250" \
			! -name "vpu" \
			! -name "venus-*" \
			-exec rm -rf {} +; \
		rm -f $(TARGET_DIR)/lib/firmware/a300_*.fw; \
		rm -f $(TARGET_DIR)/lib/firmware/a420_*.fw; \
		rm -f $(TARGET_DIR)/lib/firmware/a530_*.fw; \
		rm -f $(TARGET_DIR)/lib/firmware/yamato_*.fw; \
		rm -f $(TARGET_DIR)/lib/firmware/leia_*.fw; \
	fi

	# Logic for BCM2711: Prune firmware that no module of the rpi4 kernel can load
	# (laptop audio amps, Intel sensor hub, access point wifi, MediaTek SoCs,
	# Morse Micro wifi, Neterion 10GbE, RTL8922D)
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_BCM2711)" = "y" ]; then \
		rm -rf $(TARGET_DIR)/lib/firmware/cirrus; \
		rm -rf $(TARGET_DIR)/lib/firmware/dell; \
		rm -rf $(TARGET_DIR)/lib/firmware/ti; \
		rm -rf $(TARGET_DIR)/lib/firmware/mediatek/mt7996; \
		rm -rf $(TARGET_DIR)/lib/firmware/mediatek/mt798*; \
		rm -rf $(TARGET_DIR)/lib/firmware/mediatek/mt81*; \
		rm -rf $(TARGET_DIR)/lib/firmware/mediatek/sof*; \
		rm -rf $(TARGET_DIR)/lib/firmware/morsemicro; \
		rm -rf $(TARGET_DIR)/lib/firmware/vxge; \
		rm -f $(TARGET_DIR)/lib/firmware/rtw89/rtw8922d*; \
	fi

	# Some firmware are distributed as a symlink, for drivers to load them using a
	# defined name other than the real one. Since 9cfefbd7fbda ("Remove duplicate
	# symlinks") those symlink aren't distributed in linux-firmware but are created
	# automatically by its copy-firmware.sh script during the installation, which
	# parses the WHENCE file where symlinks are described. We follow the same logic
	# here, adding symlink only for firmwares installed in the target directory.
	cd $(TARGET_DIR)/lib/firmware && \
		sed -r -e '/^Link: (.+) -> (.+)$$/!d; s//\1 \2/' $(@D)/WHENCE | \
		while read -r f d; do \
			if test -f "$$(readlink -m "$$(dirname "$$f")/$${d}")"; then \
				$(INSTALL) -d "$$(dirname "$$f")" && \
				ln -sf "$$d" "$$f" || exit 1; \
			fi ; \
		done

	# tqftpserv serves wlanmdsp.mbn from any remoteproc dir, keep only the qrb4210 adsp
	if [ "$(BR2_PACKAGE_BATOCERA_TARGET_SM6115)" = "y" ]; then \
		find $(TARGET_DIR)/lib/firmware/qcom/qrb4210 ! -type d ! -name "adsp*" -delete; \
	fi
endef

# Apply hooks based on architecture
ifeq ($(BR2_x86_64),y)
# symlink AMD GPU firmware for 890M devices
define ALLLINUXFIRMWARES_FIX_AMD_890M
	ln -sf /lib/firmware/amdgpu/isp_4_1_1.bin $(TARGET_DIR)/lib/firmware/amdgpu/isp_4_1_0.bin
endef
ALLLINUXFIRMWARES_POST_INSTALL_TARGET_HOOKS += ALLLINUXFIRMWARES_FIX_AMD_890M
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3588),y)
# Realtek BT symlinks for RK3588 kernel compatibility
define ALLLINUXFIRMWARES_LINK_RTL_BT
	ln -sf /lib/firmware/rtl_bt/rtl8852bu_fw.bin $(TARGET_DIR)/lib/firmware/rtl8852bu_fw
	ln -sf /lib/firmware/rtl_bt/rtl8852bu_config.bin $(TARGET_DIR)/lib/firmware/rtl8852bu_config
endef
ALLLINUXFIRMWARES_POST_INSTALL_TARGET_HOOKS += ALLLINUXFIRMWARES_LINK_RTL_BT
endif

$(eval $(generic-package))
