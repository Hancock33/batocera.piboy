################################################################################
#
# vita3k
#
################################################################################
# Version: Commits on Dec 30, 2026
VITA3K_VERSION = c804ebf31ddb088818507312dcbf2ff7b6e1727a
VITA3K_SITE = https://github.com/vita3k/vita3k
VITA3K_SITE_METHOD = git
VITA3K_GIT_SUBMODULES = YES
VITA3K_LICENSE = GPL-3.0
VITA3K_DEPENDENCIES += boost libcurl openssl python-ruamel-yaml qt6base qt6multimedia qt6svg qt6tools
VITA3K_DEPENDENCIES += sdl3 xlib_libX11 zlib
VITA3K_EMULATOR_INFO = vita3k.emulator.yml

VITA3K_EXTRACT_DEPENDENCIES = host-libcurl

VITA3K_SUPPORTS_IN_SOURCE_BUILD = NO

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
VITA3K_DEPENDENCIES += libgl
endif

ifeq ($(BR2_PACKAGE_WAYLAND),y)
VITA3K_DEPENDENCIES += wayland
endif

VITA3K_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
VITA3K_CONF_OPTS += -DUSE_DISCORD_RICH_PRESENCE=OFF
VITA3K_CONF_OPTS += -DUSE_LTO=NEVER
VITA3K_CONF_OPTS += -DVITA3K_FORCE_SYSTEM_BOOST=ON
VITA3K_CONF_OPTS += -DVITA3K_USE_SYSTEM_SDL=ON

ifeq ($(BR2_X86_CPU_HAS_AVX2),y)
VITA3K_CONF_OPTS += -DXXH_X86DISPATCH_ALLOW_AVX=ON
else
VITA3K_CONF_OPTS += -DXXH_X86DISPATCH_ALLOW_AVX=OFF
endif

# Prebuilt ffmpeg, fetched at the commit of the external/ffmpeg submodule
VITA3K_FFMPEG_ARCH = $(if $(BR2_aarch64),arm64,x64)

define VITA3K_GET_FFMPEG
	set -e; \
	sha=$$(git -C $(VITA3K_DL_DIR)/git rev-parse --verify $(VITA3K_VERSION):external/ffmpeg); \
	sha=$$(echo $$sha | cut -c 1-7); \
	zip=$(VITA3K_DL_DIR)/subprojects/ffmpeg-linux-$(VITA3K_FFMPEG_ARCH)-$$sha.zip; \
	mkdir -p $(VITA3K_DL_DIR)/subprojects; \
	if ! test -s $$zip; then \
		curl -fsSL --retry 3 --connect-timeout 30 -o $$zip.tmp \
			https://github.com/Vita3K/ffmpeg-core/releases/download/$$sha/ffmpeg-linux-$(VITA3K_FFMPEG_ARCH).zip; \
		mv $$zip.tmp $$zip; \
	fi; \
	$(INSTALL) -D -m 0644 $$zip $(@D)/buildroot-build/external/ffmpeg.zip
endef

VITA3K_PRE_PATCH_HOOKS += VITA3K_GET_FFMPEG

define VITA3K_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/vita3k/
	cp -r $(@D)/buildroot-build/bin/* $(TARGET_DIR)/usr/bin/vita3k/
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
