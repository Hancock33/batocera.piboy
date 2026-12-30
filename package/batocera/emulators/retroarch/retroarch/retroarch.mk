################################################################################
#
# retroarch
#
################################################################################
# Version: Commits on Dec 30, 2026
RETROARCH_VERSION = e7a310a34e5f31d742d494da0f45a157cdb48f92
RETROARCH_SITE = $(call github,libretro,RetroArch,$(RETROARCH_VERSION))
RETROARCH_LICENSE = GPL-3.0+
RETROARCH_DEPENDENCIES = batocera-launch-libretro dejavu flac noto-cjk-fonts retroarch-assets
RETROARCH_DEPENDENCIES += host-pkgconf
# install in staging for debugging (gdb)
RETROARCH_INSTALL_STAGING = YES

$(eval $(call register,libretro.emulator.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_VULKAN,gfxbackend.libretro.emulator.yml))

RETROARCH_CONF_OPTS += --disable-cdrom
RETROARCH_CONF_OPTS += --disable-discord
RETROARCH_CONF_OPTS += --disable-gamemode
RETROARCH_CONF_OPTS += --disable-oss
RETROARCH_CONF_OPTS += --disable-qt
RETROARCH_CONF_OPTS += --enable-flac
RETROARCH_CONF_OPTS += --enable-lua
RETROARCH_CONF_OPTS += --enable-networking
RETROARCH_CONF_OPTS += --enable-ozone
RETROARCH_CONF_OPTS += --enable-rgui
RETROARCH_CONF_OPTS += --enable-threads
RETROARCH_CONF_OPTS += --enable-translate
RETROARCH_CONF_OPTS += --enable-xmb
RETROARCH_CONF_OPTS += --prefix=/usr

ifeq ($(BR2_ENABLE_DEBUG),y)
RETROARCH_CONF_OPTS += --enable-debug
endif

ifeq ($(BR2_PACKAGE_ALSA_LIB),y)
RETROARCH_CONF_OPTS += --enable-alsa
RETROARCH_DEPENDENCIES += alsa-lib
else
RETROARCH_CONF_OPTS += --disable-alsa
endif

ifeq ($(BR2_PACKAGE_FFMPEG),y)
RETROARCH_CONF_OPTS += --enable-ffmpeg
RETROARCH_DEPENDENCIES += ffmpeg
else
RETROARCH_CONF_OPTS += --disable-ffmpeg
endif

ifeq ($(BR2_PACKAGE_FREETYPE),y)
RETROARCH_CONF_OPTS += --enable-freetype
RETROARCH_DEPENDENCIES += freetype
else
RETROARCH_CONF_OPTS += --disable-freetype
endif

ifeq ($(BR2_PACKAGE_LIBDRM),y)
RETROARCH_CONF_OPTS += --enable-kms
RETROARCH_DEPENDENCIES += libdrm
endif

ifeq ($(BR2_PACKAGE_HAS_LIBOPENVG),y)
RETROARCH_DEPENDENCIES += libopenvg
endif

ifeq ($(BR2_PACKAGE_LIBXKBCOMMON),y)
RETROARCH_DEPENDENCIES += libxkbcommon
endif

ifeq ($(BR2_PACKAGE_PIPEWIRE),y)
RETROARCH_CONF_OPTS += --enable-pipewire
RETROARCH_DEPENDENCIES += pipewire
else
RETROARCH_CONF_OPTS += --disable-pipewire
endif

ifeq ($(BR2_PACKAGE_PULSEAUDIO),y)
RETROARCH_CONF_OPTS += --enable-pulse
RETROARCH_DEPENDENCIES += pulseaudio
else
RETROARCH_CONF_OPTS += --disable-pulse
endif

ifeq ($(BR2_PACKAGE_SDL2),y)
RETROARCH_CONF_OPTS += --disable-sdl3
RETROARCH_CONF_OPTS += --enable-sdl2
RETROARCH_DEPENDENCIES += sdl2
else
RETROARCH_CONF_OPTS += --disable-sdl
RETROARCH_CONF_OPTS += --disable-sdl2
endif

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
RETROARCH_DEPENDENCIES += udev
endif

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
RETROARCH_CONF_OPTS += --enable-wayland
RETROARCH_DEPENDENCIES += wayland wayland-protocols
else
RETROARCH_CONF_OPTS += --disable-wayland
endif

ifeq ($(BR2_PACKAGE_XSERVER_XORG_SERVER),y)
RETROARCH_CONF_OPTS += --enable-x11
RETROARCH_DEPENDENCIES += xserver_xorg-server
else
RETROARCH_CONF_OPTS += --disable-x11
endif

ifeq ($(BR2_PACKAGE_FONTCONFIG),y)
RETROARCH_DEPENDENCIES += fontconfig
endif

ifeq ($(BR2_PACKAGE_LIBASS),y)
RETROARCH_DEPENDENCIES += libass
endif

ifeq ($(BR2_PACKAGE_LIBFRIBIDI),y)
RETROARCH_DEPENDENCIES += libfribidi
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGBM),y)
RETROARCH_DEPENDENCIES += libgbm
endif

ifeq ($(BR2_PACKAGE_LIBV4L),y)
RETROARCH_DEPENDENCIES += libv4l
endif

ifeq ($(BR2_PACKAGE_LIBXCB),y)
RETROARCH_DEPENDENCIES += libxcb
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBX11),y)
RETROARCH_DEPENDENCIES += xlib_libX11
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXEXT),y)
RETROARCH_DEPENDENCIES += xlib_libXext
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXI),y)
RETROARCH_DEPENDENCIES += xlib_libXi
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXINERAMA),y)
RETROARCH_DEPENDENCIES += xlib_libXinerama
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXRANDR),y)
RETROARCH_DEPENDENCIES += xlib_libXrandr
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXXF86VM),y)
RETROARCH_DEPENDENCIES += xlib_libXxf86vm
endif

ifeq ($(BR2_PACKAGE_ZLIB),y)
RETROARCH_CONF_OPTS += --enable-zlib
RETROARCH_DEPENDENCIES += zlib
else
RETROARCH_CONF_OPTS += --disable-zlib
endif

ifeq ($(BR2_x86_64),y)
RETROARCH_CONF_OPTS += --disable-opengles
RETROARCH_CONF_OPTS += --disable-opengles3
RETROARCH_CONF_OPTS += --enable-opengl
RETROARCH_DEPENDENCIES += libgl
else ifeq ($(BR2_PACKAGE_BATOCERA_GLES3),y)
# don't enable --enable-opengles3_2, breaks lr-swanstation
RETROARCH_CONF_OPTS += --disable-opengl
RETROARCH_CONF_OPTS += --enable-opengles
RETROARCH_CONF_OPTS += --enable-opengles3
RETROARCH_CONF_OPTS += --enable-opengles3_1
RETROARCH_DEPENDENCIES += libgles
else ifeq ($(BR2_PACKAGE_BATOCERA_GLES2),y)
RETROARCH_CONF_OPTS += --disable-opengl
RETROARCH_CONF_OPTS += --enable-opengles
RETROARCH_DEPENDENCIES += libgles
endif

ifeq ($(BR2_PACKAGE_HAS_LIBEGL),y)
RETROARCH_CONF_OPTS += --enable-egl
RETROARCH_DEPENDENCIES += libegl
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
RETROARCH_CONF_OPTS += --enable-vulkan
RETROARCH_DEPENDENCIES += slang-shaders vulkan-headers vulkan-loader
else
RETROARCH_CONF_OPTS += --disable-vulkan
endif

ifeq ($(BR2_PACKAGE_GLSLANG),y)
RETROARCH_CONF_OPTS += --enable-glslang
RETROARCH_DEPENDENCIES += glslang
endif

ifeq ($(BR2_PACKAGE_RPI_USERLAND),y)
RETROARCH_CONF_OPTS += --enable-videocore
endif

ifeq ($(BR2_ARM_FPU_NEON_VFPV4)$(BR2_ARM_FPU_NEON)$(BR2_ARM_FPU_NEON_FP_ARMV8),y)
RETROARCH_CONF_OPTS += --enable-neon
endif

ifeq ($(call qstrip,$(BR2_GCC_TARGET_FLOAT_ABI)),hard)
RETROARCH_CONF_OPTS += --enable-floathard
endif

ifeq ($(BR2_PACKAGE_ROCKCHIP_RGA),y)
RETROARCH_DEPENDENCIES += rockchip-rga
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3326),y)
RETROARCH_CONF_OPTS += --enable-odroidgo2
endif

ifeq ($(BR2_PACKAGE_XSERVER_XORG_SERVER),)
ifeq ($(BR2_PACKAGE_MESA3D_OPENGL_EGL),y)
RETROARCH_TARGET_CFLAGS += -DEGL_NO_X11
endif
endif

ifeq ($(BR2_riscv),y)
RETROARCH_TARGET_CFLAGS += -DMESA_EGL_NO_X11_HEADERS=1
endif

define RETROARCH_CONFIGURE_CMDS
	(cd $(@D); rm -rf config.cache; \
		$(TARGET_CONFIGURE_ARGS) \
		$(TARGET_CONFIGURE_OPTS) \
		CFLAGS="$(TARGET_CFLAGS) $(RETROARCH_TARGET_CFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS) $(RETROARCH_TARGET_LDFLAGS) -lc" \
		CROSS_COMPILE="$(HOST_DIR)/bin/" \
		./configure \
		$(RETROARCH_CONF_OPTS) \
	)
endef

define RETROARCH_BUILD_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/gfx/video_filters
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/libretro-common/audio/dsp_filters
endef

define RETROARCH_INSTALL_TARGET_CMDS
	$(MAKE) CXX="$(TARGET_CXX)" -C $(@D) DESTDIR=$(TARGET_DIR) install

	$(INSTALL) -d $(TARGET_DIR)/usr/share/video_filters
	cp $(@D)/gfx/video_filters/*.so $(TARGET_DIR)/usr/share/video_filters
	cp $(@D)/gfx/video_filters/*.filt $(TARGET_DIR)/usr/share/video_filters

	$(INSTALL) -d $(TARGET_DIR)/usr/share/audio_filters
	cp $(@D)/libretro-common/audio/dsp_filters/*.so $(TARGET_DIR)/usr/share/audio_filters
	cp $(@D)/libretro-common/audio/dsp_filters/*.dsp $(TARGET_DIR)/usr/share/audio_filters
endef

define RETROARCH_INSTALL_STAGING_CMDS
	$(MAKE) CXX="$(TARGET_CXX)" -C $(@D) DESTDIR=$(STAGING_DIR) install
endef

define RETROARCH_LIBRETRO_FFMPEG_INSTALL
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/cores/libretro-ffmpeg/Makefile
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" LD="$(TARGET_LD)" -C $(@D)/cores/libretro-ffmpeg
	$(INSTALL) -D $(@D)/cores/libretro-ffmpeg/ffmpeg_libretro.so $(TARGET_DIR)/usr/lib/libretro/ffmpeg_libretro.so
endef
RETROARCH_POST_INSTALL_TARGET_HOOKS += RETROARCH_LIBRETRO_FFMPEG_INSTALL

$(eval $(generic-package))
$(eval $(emulator-info-package))

# DEFINITION OF LIBRETRO PLATFORM
RETROARCH_LIBRETRO_PLATFORM = unix

ifeq ($(BR2_arm),y)
RETROARCH_LIBRETRO_PLATFORM += armv7
else ifeq ($(BR2_aarch64),y)
RETROARCH_LIBRETRO_PLATFORM += arm64
endif

ifeq ($(BR2_ARM_CPU_HAS_NEON),y)
RETROARCH_LIBRETRO_PLATFORM += neon
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2836),y)
RETROARCH_LIBRETRO_PLATFORM += rpi2
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2837),y)
RETROARCH_LIBRETRO_PLATFORM += rpi3_64
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2711),y)
RETROARCH_LIBRETRO_PLATFORM += rpi4_64
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_BCM2712),y)
RETROARCH_LIBRETRO_PLATFORM += rpi5_64
endif
