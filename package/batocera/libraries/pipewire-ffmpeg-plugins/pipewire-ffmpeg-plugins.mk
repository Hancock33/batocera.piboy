################################################################################
#
# pipewire-ffmpeg-plugins
#
################################################################################
# Version: Commits on Oct 29, 2026
PIPEWIRE_FFMPEG_PLUGINS_VERSION = $(PIPEWIRE_VERSION)
PIPEWIRE_FFMPEG_PLUGINS_SOURCE = pipewire-$(PIPEWIRE_VERSION).tar.bz2
PIPEWIRE_FFMPEG_PLUGINS_SITE = https://gitlab.freedesktop.org/pipewire/pipewire/-/archive/$(PIPEWIRE_VERSION)
PIPEWIRE_FFMPEG_PLUGINS_LICENSE = MIT, LGPL-2.1+
PIPEWIRE_FFMPEG_PLUGINS_LICENSE_FILES = COPYING LICENSE
PIPEWIRE_FFMPEG_PLUGINS_DEPENDENCIES = ffmpeg pipewire
PIPEWIRE_FFMPEG_PLUGINS_DEPENDENCIES += host-pkgconf

PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += --wrap-mode=default
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dalsa=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Daudioconvert=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Daudiomixer=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Daudiotestsrc=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Davahi=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Davb=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dbluez5=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dbluez5-codec-opus=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dcompress-offload=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dcontrol=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Ddbus=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Ddocs=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Decho-cancel-webrtc=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Devl=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dexamples=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dffmpeg=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dflatpak=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dgsettings=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dgstreamer=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dinstalled_tests=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Djack=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlegacy-rtkit=false
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlibcamera=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlibcanberra=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlibpulse=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlibsystemd=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlibusb=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlogind=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dlv2=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dman=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dopus=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpipewire-alsa=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpipewire-jack=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpipewire-v4l2=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Draop=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dreadline=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsdl2=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsession-managers=
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dspa-plugins=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsupport=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsystemd-system-service=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsystemd-user-service=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dtest=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dtests=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dudev=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dv4l2=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dvideoconvert=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dvideotestsrc=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dvolume=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dvulkan=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dx11=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dx11-xfixes=disabled

ifeq ($(BR2_PACKAGE_LIBSNDFILE),y)
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpw-cat=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpw-cat-ffmpeg=enabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsndfile=enabled
PIPEWIRE_FFMPEG_PLUGINS_DEPENDENCIES += libsndfile

define PIPEWIRE_FFMPEG_PLUGINS_INSTALL_PW_CAT
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/src/tools/pw-cat $(TARGET_DIR)/usr/bin/pw-cat
endef
PIPEWIRE_FFMPEG_PLUGINS_POST_INSTALL_TARGET_HOOKS += PIPEWIRE_FFMPEG_PLUGINS_INSTALL_PW_CAT
else
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpw-cat=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dpw-cat-ffmpeg=disabled
PIPEWIRE_FFMPEG_PLUGINS_CONF_OPTS += -Dsndfile=disabled
endif

define PIPEWIRE_FFMPEG_PLUGINS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/spa-0.2/ffmpeg $(@D)/buildroot-build/spa/plugins/ffmpeg/libspa-ffmpeg.so
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/spa-0.2/videoconvert $(@D)/buildroot-build/spa/plugins/videoconvert/libspa-videoconvert.so
endef

$(eval $(meson-package))
