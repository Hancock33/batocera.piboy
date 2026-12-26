################################################################################
#
# moonlight-embedded
#
################################################################################
# Version: Commits on Dec 26, 2026
MOONLIGHT_EMBEDDED_VERSION = 4757408b531af0ac85e0a9f02a9968c47374e431
MOONLIGHT_EMBEDDED_SITE = https://github.com/moonlight-stream/moonlight-embedded.git
MOONLIGHT_EMBEDDED_SITE_METHOD = git
MOONLIGHT_EMBEDDED_GIT_SUBMODULES = YES
MOONLIGHT_EMBEDDED_LICENSE = GPL-3.0
MOONLIGHT_EMBEDDED_DEPENDENCIES += alsa-lib avahi expat ffmpeg libcec libcurl libevdev
MOONLIGHT_EMBEDDED_DEPENDENCIES += moonlight-common openssl opus sdl2 udev util-linux

MOONLIGHT_EMBEDDED_CONF_OPTS += "-DCMAKE_INSTALL_SYSCONFDIR=/etc"

ifeq ($(BR2_PACKAGE_XORG7),y)
MOONLIGHT_EMBEDDED_CONF_OPTS += -DENABLE_X11=ON
else
MOONLIGHT_EMBEDDED_CONF_OPTS += -DENABLE_X11=OFF
endif

ifeq ($(BR2_PACKAGE_LIBVA_INTEL_DRIVER),y)
MOONLIGHT_EMBEDDED_DEPENDENCIES += intel-mediadriver libva-intel-driver
endif
ifneq ($(BR2_PACKAGE_HOST_LINUX_HEADERS_CUSTOM_4_4),y)
ifeq ($(BR2_PACKAGE_ROCKCHIP_RGA)$(BR2_PACKAGE_ROCKCHIP_MPP),yy)
MOONLIGHT_EMBEDDED_DEPENDENCIES += ffmpeg-rockchip rockchip-mpp rockchip-rga
endif
endif

define MOONLIGHT_EMBEDDED_INSTALL_SCRIPTS
	$(INSTALL) -D -m 0644 $(MOONLIGHT_EMBEDDED_PKGDIR)/moonlight.conf $(TARGET_DIR)/usr/share/moonlight-embedded/moonlight.conf
	$(INSTALL) -D -m 0755 $(MOONLIGHT_EMBEDDED_PKGDIR)/batocera-moonlight $(TARGET_DIR)/usr/bin/batocera-moonlight
endef

MOONLIGHT_EMBEDDED_POST_INSTALL_TARGET_HOOKS += MOONLIGHT_EMBEDDED_INSTALL_SCRIPTS

$(eval $(cmake-package))
