################################################################################
#
# odin
#
################################################################################
# Version: Commits on Dec 03, 2026
ODIN_VERSION = v0.1.2
ODIN_SITE = $(call github,Tovarichtch,Odin,$(ODIN_VERSION))
ODIN_LICENSE = GPL-3.0+
ODIN_LICENSE_FILES = LICENSE
ODIN_DEPENDENCIES = jansson sdl3 vulkan-headers xlib_libX11
ODIN_DEPENDENCIES += host-glslang host-pkgconf
ODIN_EMULATOR_INFO = odin.emulator.yml

ODIN_CONF_OPTS += -DGLSLANG=$(HOST_DIR)/bin/glslangValidator
ODIN_CONF_OPTS += -DODIN_BUNDLED_LIBS=OFF
ODIN_CONF_OPTS += -DODIN_NATIVE=OFF
ODIN_CONF_OPTS += -DODIN_VERSION=$(ODIN_VERSION)

ifeq ($(BR2_x86_64),y)
ODIN_DEPENDENCIES += libgl libglew
else
ODIN_DEPENDENCIES += libgles
ODIN_CONF_OPTS += -DODIN_GLES=ON
endif

define ODIN_INSTALL_NVRAM
	$(INSTALL) -d $(TARGET_DIR)/usr/share/odin/nvram
	$(TAR) -xJf $(ODIN_PKGDIR)/nvram.tar.xz -C $(TARGET_DIR)/usr/share/odin/nvram
endef

ODIN_POST_INSTALL_TARGET_HOOKS += ODIN_INSTALL_NVRAM

$(eval $(cmake-package))
$(eval $(emulator-info-package))
