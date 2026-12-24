################################################################################
#
# duckstation
#
################################################################################
# Version: Commits on Dec 24, 2026
DUCKSTATION_VERSION = 5d7bb47b5920a14b691147ac1da0b1fd421970ff
DUCKSTATION_SITE = $(call github,stenzek,duckstation,$(DUCKSTATION_VERSION))
DUCKSTATION_LICENSE = CC-BY-NC-ND-4.0, PolyForm-Strict-1.0.0
DUCKSTATION_LICENSE_FILES = LICENSE
DUCKSTATION_DEPENDENCIES += boost cpuinfo duckstation-common duckstation-patches ecm ffmpeg fmt
DUCKSTATION_DEPENDENCIES += fontconfig freetype harfbuzz jpeg libbacktrace libcurl libdrm libevdev
DUCKSTATION_DEPENDENCIES += libpng libsoundtouch libxcb libxkbcommon libzip noto-cjk-fonts plutosvg
DUCKSTATION_DEPENDENCIES += plutovg qt6base qt6svg qt6tools sdl3 spirv-cross sqlite stenzek-shaderc
DUCKSTATION_DEPENDENCIES += udev wayland webp xlib_libX11 zlib zstd
DUCKSTATION_DEPENDENCIES += host-clang host-spirv-cross
DUCKSTATION_EMULATOR_INFO = duckstation.duckstation.core.yml

DUCKSTATION_SUPPORTS_IN_SOURCE_BUILD = NO

DUCKSTATION_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE
DUCKSTATION_CONF_OPTS += -DCMAKE_CXX_FLAGS_RELEASE="-O3 -DNDEBUG"
DUCKSTATION_CONF_OPTS += -DCMAKE_C_FLAGS_RELEASE="-O3 -DNDEBUG"
DUCKSTATION_CONF_OPTS += -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON
DUCKSTATION_CONF_OPTS += -DCMAKE_PREFIX_PATH=$(STAGING_DIR)/stenzek-shaderc
DUCKSTATION_CONF_OPTS += -DENABLE_DISCORD_PRESENCE=OFF

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
DUCKSTATION_DEPENDENCIES += qt6wayland
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
DUCKSTATION_CONF_OPTS += -DENABLE_VULKAN=ON
else
DUCKSTATION_CONF_OPTS += -DENABLE_VULKAN=OFF
endif

define DUCKSTATION_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/bin/duckstation
	cp -r $(@D)/buildroot-build/bin $(TARGET_DIR)/usr/bin/duckstation
	rm -f $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSans*.ttf
	ln -sf /usr/share/fonts/truetype/noto/NotoSansJP-VF.ttf $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSansJP-VariableFont_wght.ttf
	ln -sf /usr/share/fonts/truetype/noto/NotoSansKR-VF.ttf $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSansKR-VariableFont_wght.ttf
	ln -sf /usr/share/fonts/truetype/noto/NotoSansSC-VF.ttf $(TARGET_DIR)/usr/bin/duckstation/resources/fonts/NotoSansSC-VariableFont_wght.ttf
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/bin/duckstation/resources/fonts $(DUCKSTATION_PKGDIR)/fa-solid-900.ttf
	ln -sf /usr/share/duckstation/cheats.zip $(TARGET_DIR)/usr/bin/duckstation/resources/cheats.zip
	ln -sf /usr/share/duckstation/patches.zip $(TARGET_DIR)/usr/bin/duckstation/resources/patches.zip
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
