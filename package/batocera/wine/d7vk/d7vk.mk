################################################################################
#
# d7vk
#
################################################################################
# Version: Commits on Dec 05, 2026
D7VK_VERSION = v2.5
D7VK_SOURCE = d7vk-$(D7VK_VERSION).zip
D7VK_SITE = https://github.com/WinterSnowfall/d7vk/releases/download/$(D7VK_VERSION)
D7VK_LICENSE = Zlib

define D7VK_EXTRACT_CMDS
	$(INSTALL) -d $(@D)/target && $(UNZIP) -q -o $(D7VK_DL_DIR)/$(D7VK_SOURCE) -d $(@D)/target
endef

define D7VK_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/wine/d7vk
	cp -pr $(@D)/target/d7vk-$(D7VK_VERSION)/x32 $(TARGET_DIR)/usr/wine/d7vk/
endef

$(eval $(generic-package))
