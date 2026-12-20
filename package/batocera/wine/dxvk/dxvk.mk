################################################################################
#
# dxvk
#
################################################################################
# Version: Commits on Dec 08, 2026
DXVK_VERSION = v3.2.1
DXVK_SOURCE = dxvk-$(patsubst v%,%,$(DXVK_VERSION)).tar.gz
DXVK_SITE = https://github.com/doitsujin/dxvk/releases/download/$(DXVK_VERSION)
DXVK_LICENSE = Zlib

DXVK_EXTRA_DOWNLOADS = https://raw.githubusercontent.com/doitsujin/dxvk/$(DXVK_VERSION)/dxvk.conf

define DXVK_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/target && cd $(@D)/target && tar xf $(DL_DIR)/$(DXVK_DL_SUBDIR)/$(DXVK_SOURCE)
endef

define DXVK_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/wine/dxvk
	cp -pr $(@D)/target/dxvk-$(patsubst v%,%,$(DXVK_VERSION))/x32 $(@D)/target/dxvk-$(patsubst v%,%,$(DXVK_VERSION))/x64 $(TARGET_DIR)/usr/wine/dxvk/
	# dxvk.conf
	$(INSTALL) -D -m 0644 $(DXVK_DL_DIR)/dxvk.conf $(TARGET_DIR)/usr/share/batocera/datainit/system/wine/dxvk.conf
endef

$(eval $(generic-package))
