################################################################################
#
# duckstation
#
################################################################################
# Version: Commits on Dec 31, 2026
DUCKSTATION_VERSION = 3c143e0879123e1355a5b03b8885c04d787f6a3c
# from git describe, update it with the version
DUCKSTATION_BUILD_NUMBER = 13419
DUCKSTATION_SITE = $(call github,stenzek,duckstation,$(DUCKSTATION_VERSION))
DUCKSTATION_LICENSE = CC-BY-NC-ND-4.0, PolyForm-Strict-1.0.0
DUCKSTATION_LICENSE_FILES = LICENSE
DUCKSTATION_DEPENDENCIES += cpuinfo duckstation-patches ecm ffmpeg
DUCKSTATION_DEPENDENCIES += fontconfig freetype harfbuzz jpeg libbacktrace libcurl libpng
DUCKSTATION_DEPENDENCIES += libsoundtouch libxcb libzip noto-cjk-fonts plutosvg plutovg qt6base
DUCKSTATION_DEPENDENCIES += qt6tools sdl3 spirv-cross sqlite stenzek-shaderc
DUCKSTATION_DEPENDENCIES += udev wayland webp xlib_libX11 zlib zstd
$(eval $(call register,duckstation.emulator.yml))
$(eval $(call register,duckstation.duckstation.core.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_VULKAN,gfxbackend.duckstation.emulator.yml))

DUCKSTATION_SUPPORTS_IN_SOURCE_BUILD = NO

DUCKSTATION_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE
DUCKSTATION_CONF_OPTS += -DCMAKE_CXX_FLAGS_RELEASE="-O3 -DNDEBUG"
DUCKSTATION_CONF_OPTS += -DCMAKE_C_FLAGS_RELEASE="-O3 -DNDEBUG"
DUCKSTATION_CONF_OPTS += -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON
DUCKSTATION_CONF_OPTS += -DCMAKE_PREFIX_PATH=$(STAGING_DIR)/stenzek-shaderc
DUCKSTATION_CONF_OPTS += -DDISABLE_PCH=ON
DUCKSTATION_CONF_OPTS += -DENABLE_DISCORD_PRESENCE=OFF

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
DUCKSTATION_DEPENDENCIES += qt6wayland
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
DUCKSTATION_CONF_OPTS += -DENABLE_VULKAN=ON
else
DUCKSTATION_CONF_OPTS += -DENABLE_VULKAN=OFF
endif

# the tarball has no git history for gen_scmversion.sh, its files have the commit date
define DUCKSTATION_SET_SCMVERSION
	$(SED) 's|^HASH=.*|HASH=$(DUCKSTATION_VERSION)|' \
		-e 's|^BRANCH=.*|BRANCH=master|' \
		-e 's|^TAG=.*|TAG=0.1-$(DUCKSTATION_BUILD_NUMBER)-g$(shell echo $(DUCKSTATION_VERSION) | cut -c1-7)|' \
		-e "s|^DATE=.*|DATE=`date -u -r $(@D)/LICENSE +%Y-%m-%dT%H:%M:%S+00:00`|" \
		$(@D)/src/scmversion/gen_scmversion.sh
endef
DUCKSTATION_POST_PATCH_HOOKS += DUCKSTATION_SET_SCMVERSION

define DUCKSTATION_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/bin/duckstation
	cp -r $(@D)/buildroot-build/bin $(TARGET_DIR)/usr/bin/duckstation
	rm -f $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSans*.ttf
	rm -f $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/fa-solid-900.woff2
	ln -sf /usr/share/fonts/truetype/noto/NotoSansJP-VF.ttf $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSansJP-VariableFont_wght.ttf
	ln -sf /usr/share/fonts/truetype/noto/NotoSansKR-VF.ttf $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSansKR-VariableFont_wght.ttf
	ln -sf /usr/share/fonts/truetype/noto/NotoSansSC-VF.ttf $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSansSC-VariableFont_wght.ttf
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/bin/duckstation/resources/fonts $(DUCKSTATION_PKGDIR)/fa-solid-900.ttf
	ln -sf /usr/share/duckstation/cheats.zip $(TARGET_DIR)/usr/bin/duckstation/resources/cheats.zip
	ln -sf /usr/share/duckstation/patches.zip $(TARGET_DIR)/usr/bin/duckstation/resources/patches.zip
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
