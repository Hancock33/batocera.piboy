################################################################################
#
# uboot-anbernic-h700
#
################################################################################
# Version: Commits on Oct 05, 2026
UBOOT_ANBERNIC_H700_VERSION = 2026.10
UBOOT_ANBERNIC_H700_SOURCE = u-boot-$(UBOOT_ANBERNIC_H700_VERSION).tar.bz2
UBOOT_ANBERNIC_H700_SITE = https://u-boot.osuosl.org
UBOOT_ANBERNIC_H700_LICENSE = GPL-2.0+
UBOOT_ANBERNIC_H700_LICENSE_FILES = Licenses/README
UBOOT_ANBERNIC_H700_USE_GCC = YES

UBOOT_ANBERNIC_H700_INSTALL_IMAGES = YES

# Arm Trusted Firmware
UBOOT_ANBERNIC_H700_TFA_VERSION = lts-v2.14.3
UBOOT_ANBERNIC_H700_EXTRA_DOWNLOADS = \
	https://github.com/ARM-software/arm-trusted-firmware/archive/refs/tags/$(UBOOT_ANBERNIC_H700_TFA_VERSION).tar.gz

# SRAM stub BL31 runs for PSCI SYSTEM_SUSPEND, built from this U-Boot's DRAM driver
UBOOT_ANBERNIC_H700_STUB_VERSION = 712653d11230b2450061ddb8e25f31e072da7a48
UBOOT_ANBERNIC_H700_EXTRA_DOWNLOADS += \
	https://github.com/Jacob-Matthew-Cook/h700-suspend-stub/archive/$(UBOOT_ANBERNIC_H700_STUB_VERSION).tar.gz

UBOOT_ANBERNIC_H700_DEPENDENCIES = host-bison host-dtc host-flex host-gnutls host-openssl
UBOOT_ANBERNIC_H700_DEPENDENCIES += host-pkgconf host-python-pyelftools host-python-setuptools host-swig

# Extract Arm Trusted Firmware
define UBOOT_ANBERNIC_H700_EXTRACT_TFA
	$(INSTALL) -d $(@D)/tf-a
	$(TAR) -xf $(UBOOT_ANBERNIC_H700_DL_DIR)/$(UBOOT_ANBERNIC_H700_TFA_VERSION).tar.gz \
		-C $(@D)/tf-a --strip-components=1
	$(INSTALL) -d $(@D)/suspend-stub
	$(TAR) -xf $(UBOOT_ANBERNIC_H700_DL_DIR)/$(UBOOT_ANBERNIC_H700_STUB_VERSION).tar.gz \
		-C $(@D)/suspend-stub --strip-components=1
endef

define UBOOT_ANBERNIC_H700_COPY_DEFCONFIGS
	cp -f $(UBOOT_ANBERNIC_H700_PKGDIR)/anbernic_rg35xx_h700_lpddr3_defconfig \
	    $(@D)/configs/anbernic_rg35xx_h700_lpddr3_defconfig
	cp -f $(UBOOT_ANBERNIC_H700_PKGDIR)/anbernic_rg35xx_h700_lpddr4_defconfig \
	    $(@D)/configs/anbernic_rg35xx_h700_lpddr4_defconfig
endef

UBOOT_ANBERNIC_H700_POST_EXTRACT_HOOKS += UBOOT_ANBERNIC_H700_EXTRACT_TFA
UBOOT_ANBERNIC_H700_POST_EXTRACT_HOOKS += UBOOT_ANBERNIC_H700_COPY_DEFCONFIGS

# H700 belongs to the sun50i_h616 family
UBOOT_ANBERNIC_H700_TFA_PLAT = sun50i_h616
UBOOT_ANBERNIC_H700_BL31 = $(@D)/tf-a/build/$(UBOOT_ANBERNIC_H700_TFA_PLAT)/release/bl31.bin
UBOOT_ANBERNIC_H700_STUB_DIR = $(@D)/suspend-stub

UBOOT_ANBERNIC_H700_MAKE_OPTS = CROSS_COMPILE="$(TARGET_CROSS)"
UBOOT_ANBERNIC_H700_MAKE_OPTS += HOSTCFLAGS="$(HOST_CFLAGS)"
UBOOT_ANBERNIC_H700_MAKE_OPTS += HOSTLDFLAGS="$(HOST_LDFLAGS)"
UBOOT_ANBERNIC_H700_MAKE_OPTS += BL31=$(UBOOT_ANBERNIC_H700_BL31)
UBOOT_ANBERNIC_H700_MAKE_OPTS += SCP=/dev/null

UBOOT_ANBERNIC_H700_BOARDS = \
	anbernic_rg35xx_h700:anbernic_rg35xx_h700_lpddr4_defconfig \
	anbernic_rg35xx_h700_lpddr3:anbernic_rg35xx_h700_lpddr3_defconfig

define UBOOT_ANBERNIC_H700_BUILD_CMDS
	# One suspend stub per DRAM type; BL31 embeds both and picks the one matching the controller
	for dram in lpddr4 lpddr3; do \
		$(INSTALL) -d $(UBOOT_ANBERNIC_H700_STUB_DIR)/build-$${dram} && \
		$(TARGET_MAKE_ENV) $(MAKE) -C $(UBOOT_ANBERNIC_H700_STUB_DIR)/build-$${dram} \
			-f $(UBOOT_ANBERNIC_H700_STUB_DIR)/Makefile \
			SRC_DIR=$(UBOOT_ANBERNIC_H700_STUB_DIR) \
			UBOOT_DIR=$(@D) \
			ATF_DIR=$(@D)/tf-a \
			DEFCONFIG=$(@D)/configs/anbernic_rg35xx_h700_$${dram}_defconfig \
			OUT=suspend_stub_$${dram}.bin \
			CROSS_COMPILE="$(TARGET_CROSS)" || exit 1; \
	done

	# Build TF-A (BL31) once
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/tf-a \
		CROSS_COMPILE="$(TARGET_CROSS)" \
		PLAT=$(UBOOT_ANBERNIC_H700_TFA_PLAT) \
		SUNXI_SYSTEM_SUSPEND=1 \
		SUNXI_SUSPEND_STUB=$(UBOOT_ANBERNIC_H700_STUB_DIR)/suspend_stub_lpddr4.bin \
		SUNXI_SUSPEND_STUB2=$(UBOOT_ANBERNIC_H700_STUB_DIR)/suspend_stub_lpddr3.bin \
		bl31

	# Build each U-Boot variant
	for pair in $(UBOOT_ANBERNIC_H700_BOARDS); do \
		board=$${pair%%:*}; \
		defconfig=$${pair##*:}; \
		echo "---- Building Mainline U-Boot for $${board} ($${defconfig}) ----"; \
		$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(UBOOT_ANBERNIC_H700_MAKE_OPTS) mrproper && \
		$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(UBOOT_ANBERNIC_H700_MAKE_OPTS) $${defconfig} && \
		$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(UBOOT_ANBERNIC_H700_MAKE_OPTS) && \
		$(INSTALL) -d $(@D)/staging/$${board} && \
		cp $(@D)/u-boot-sunxi-with-spl.bin $(@D)/staging/$${board}/ || exit 1; \
	done

	# Compile DT overlay for DDR3 boards
	$(HOST_DIR)/bin/dtc -@ -I dts -O dtb \
		-o $(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo \
		$(UBOOT_ANBERNIC_H700_PKGDIR)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dts

	$(@D)/tools/mkimage -C none -A arm64 -T script \
		-d $(UBOOT_ANBERNIC_H700_PKGDIR)/boot.cmd $(@D)/boot.scr
endef

define UBOOT_ANBERNIC_H700_INSTALL_IMAGES_CMDS
	for pair in $(UBOOT_ANBERNIC_H700_BOARDS); do \
		board=$${pair%%:*}; \
		$(INSTALL) -d $(BINARIES_DIR)/$${board}; \
		cp $(@D)/staging/$${board}/u-boot-sunxi-with-spl.bin \
			$(BINARIES_DIR)/$${board}/u-boot-sunxi-with-spl.bin; \
	done
	cp $(@D)/sun50i-h700-anbernic-rg35xx-2024-ddr3.dtbo $(BINARIES_DIR)/
	cp $(@D)/boot.scr $(BINARIES_DIR)/
endef

$(eval $(generic-package))
