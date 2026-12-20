################################################################################
#
# vkd3d-proton
#
################################################################################
# Version: Commits on Dec 04, 2026
VKD3D_PROTON_VERSION = v3.2
VKD3D_PROTON_SOURCE = vkd3d-proton-$(patsubst v%,%,$(VKD3D_PROTON_VERSION)).tar.zst
VKD3D_PROTON_SITE = https://github.com/HansKristian-Work/vkd3d-proton/releases/download/$(VKD3D_PROTON_VERSION)
VKD3D_PROTON_LICENSE = LGPL-2.1+
VKD3D_PROTON_LICENSE_FILES = LICENSE
VKD3D_PROTON_DEPENDENCIES = host-zstd

define VKD3D_PROTON_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/target
	cd $(@D)/target && $(HOST_DIR)/bin/zstd -cd $(DL_DIR)/$(VKD3D_PROTON_DL_SUBDIR)/$(VKD3D_PROTON_SOURCE) | tar xf -
endef

define VKD3D_PROTON_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/wine/dxvk/x32 $(@D)/target/vkd3d-proton-$(patsubst v%,%,$(VKD3D_PROTON_VERSION))/x86/*.dll
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/wine/dxvk/x64 $(@D)/target/vkd3d-proton-$(patsubst v%,%,$(VKD3D_PROTON_VERSION))/x64/*.dll
endef

$(eval $(generic-package))
