################################################################################
#
# libretro-odin
#
################################################################################
# Version: Commits on Dec 17, 2026
LIBRETRO_ODIN_VERSION = 4fe651b5a7ed4b976f4b327e092349ecfe67d41e
LIBRETRO_ODIN_SITE = https://github.com/WizzardSK/odin-libretro.git
LIBRETRO_ODIN_SITE_METHOD = git
LIBRETRO_ODIN_GIT_SUBMODULES = YES
LIBRETRO_ODIN_LICENSE = GPL-3.0+
LIBRETRO_ODIN_LICENSE_FILES = LICENSE
LIBRETRO_ODIN_DEPENDENCIES = libgl libglvnd
LIBRETRO_ODIN_DEPENDENCIES += host-glslang
LIBRETRO_ODIN_EMULATOR_INFO = odin.libretro.core.yml

LIBRETRO_ODIN_SUPPORTS_IN_SOURCE_BUILD = NO

LIBRETRO_ODIN_CONF_OPTS += -DODIN_LIBRETRO=ON
LIBRETRO_ODIN_CONF_OPTS += -DODIN_NATIVE=OFF
LIBRETRO_ODIN_CONF_OPTS += -DGLSLANG=$(HOST_DIR)/bin/glslangValidator
LIBRETRO_ODIN_CONF_OPTS += -DODIN_VERSION=$(shell echo $(LIBRETRO_ODIN_VERSION) | cut -c1-7)

define LIBRETRO_ODIN_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/buildroot-build/odin_libretro.so $(TARGET_DIR)/usr/lib/libretro/odin_libretro.so
	$(INSTALL) -D -m 0644 $(@D)/odin_libretro.info $(TARGET_DIR)/usr/share/libretro/info/odin_libretro.info
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
