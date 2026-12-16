################################################################################
#
# gxvk
#
################################################################################
# Version: Commits on Oct 17, 2026
GXVK_VERSION = v0.1
GXVK_SOURCE = gxvk-$(GXVK_VERSION).zip
GXVK_SITE = https://github.com/CkNoSFeRaTU/gxvk/releases/download/$(GXVK_VERSION)
GXVK_LICENSE = Zlib

define GXVK_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/target && $(UNZIP) -q -o $(GXVK_DL_DIR)/$(GXVK_SOURCE) -d $(@D)/target
endef

# glide dlls sit next to dxvk's, where batocera-wine links them from
define GXVK_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/wine/dxvk/x32
	cp -p $(@D)/target/x32/glide.dll $(@D)/target/x32/glide2x.dll $(@D)/target/x32/glide3x.dll $(TARGET_DIR)/usr/wine/dxvk/x32/
endef

$(eval $(generic-package))
