################################################################################
#
# wine-x86
#
################################################################################
# Version: Commits on Nov 30, 2026
WINE_X86_VERSION = 20261130
WINE_X86_SOURCE = batocera-x86-32bit-libs-$(WINE_X86_VERSION).tar.xz
WINE_X86_SITE = https://github.com/Hancock33/batocera-32bit-libs/releases/download/$(WINE_X86_VERSION)

ifeq ($(BR2_aarch64),y)
# box64 runs gaelco-loader with the native libraries it wraps, so only the
# loader and the 32-bit libraries it cannot wrap are installed
WINE_X86_LIBS = libchdr.so.0 libglut.so.3 libICE.so.6 libSM.so.6 libXau.so.6 \
	libXdmcp.so.6 libXmu.so.6 libXt.so.6 libz.so.1

define WINE_X86_INSTALL_TARGET_CMDS
	mkdir -p $(@D)/target $(TARGET_DIR)/usr/bin/gaelco-loader $(TARGET_DIR)/lib32
	$(TAR) xf $(WINE_X86_DL_DIR)/$(WINE_X86_SOURCE) -C $(@D)/target
	cp -fv $(@D)/target/usr/bin/gaelco-loader/* $(TARGET_DIR)/usr/bin/gaelco-loader/
	cp -fLv $(addprefix $(@D)/target/lib32/,$(WINE_X86_LIBS)) $(TARGET_DIR)/lib32/
endef

WINE_X86_BIN_ARCH_EXCLUDE = /lib32 /usr/bin/gaelco-loader
else
define WINE_X86_INSTALL_TARGET_CMDS
	$(TAR) xf $(WINE_X86_DL_DIR)/$(WINE_X86_SOURCE) -C $(TARGET_DIR)
	find $(TARGET_DIR)/usr/wine -type f -name "*.a" -delete
endef
endif

$(eval $(generic-package))
