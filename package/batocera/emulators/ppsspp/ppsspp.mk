################################################################################
#
# ppsspp
#
################################################################################
# Version: Commits on Dec 22, 2026
PPSSPP_VERSION = v2.0.2
PPSSPP_SITE = https://github.com/hrydgard/ppsspp.git
PPSSPP_SITE_METHOD = git
PPSSPP_GIT_SUBMODULES = YES
PPSSPP_LICENSE = GPL-2.0
PPSSPP_DEPENDENCIES += fontconfig libcurl libfribidi libpng libzip sdl3 sdl3_ttf zlib
PPSSPP_DEPENDENCIES += zstd

$(eval $(call register,ppsspp.emulator.yml))
$(eval $(call register-if-kconfig,BR2_PACKAGE_BATOCERA_VULKAN,gfxbackend.ppsspp.emulator.yml))

PPSSPP_CONF_OPTS += -DANDROID=OFF
PPSSPP_CONF_OPTS += -DAPPLE=OFF
PPSSPP_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
PPSSPP_CONF_OPTS += -DCMAKE_SYSTEM_NAME=Linux
PPSSPP_CONF_OPTS += -DHEADLESS=OFF
PPSSPP_CONF_OPTS += -DMOBILE_DEVICE=OFF
PPSSPP_CONF_OPTS += -DSIMULATOR=OFF
PPSSPP_CONF_OPTS += -DUNITTEST=OFF
PPSSPP_CONF_OPTS += -DUSE_DISCORD=OFF
PPSSPP_CONF_OPTS += -DUSE_FFMPEG=ON
PPSSPP_CONF_OPTS += -DUSE_SYSTEM_FFMPEG=OFF
PPSSPP_CONF_OPTS += -DUSE_SYSTEM_LIBPNG=ON
PPSSPP_CONF_OPTS += -DUSE_SYSTEM_LIBZIP=ON
PPSSPP_CONF_OPTS += -DUSE_SYSTEM_ZSTD=ON
PPSSPP_CONF_OPTS += -DUSING_FBDEV=ON
PPSSPP_CONF_OPTS += -DWIN32=OFF

PPSSPP_TARGET_CFLAGS = $(TARGET_CFLAGS)
PPSSPP_TARGET_BINARY = PPSSPPSDL

# make sure to select glvnd and depends on glew / glu because of X11 desktop GL
ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_ANY),y)
PPSSPP_CONF_OPTS += -DOpenGL_GL_PREFERENCE=GLVND
PPSSPP_DEPENDENCIES += libgl libglew libglu
else
# the other boards use GLES
PPSSPP_DEPENDENCIES += libegl libgles
endif

# enable vulkan if we are building with it
ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
PPSSPP_CONF_OPTS += -DUSE_VULKAN_DISPLAY_KHR=ON
PPSSPP_CONF_OPTS += -DVULKAN=ON
else
PPSSPP_CONF_OPTS += -DVULKAN=OFF
endif
# enable x11/vulkan interface only if xorg
ifeq ($(BR2_PACKAGE_XORG7),y)
PPSSPP_DEPENDENCIES += xlib_libX11
PPSSPP_CONF_OPTS += -DUSING_X11_VULKAN=ON
else
PPSSPP_CONF_OPTS += -DUSING_X11_VULKAN=OFF
PPSSPP_TARGET_CFLAGS += -DEGL_NO_X11=1 -DMESA_EGL_NO_X11_HEADERS=1
endif

# arm
ifeq ($(BR2_arm),y)
PPSSPP_CONF_OPTS += -DARM=ON
PPSSPP_CONF_OPTS += -DARMV7=ON
PPSSPP_CONF_OPTS += -DUSING_EGL=OFF
PPSSPP_CONF_OPTS += -DUSING_GLES2=ON
endif

ifeq ($(BR2_aarch64),y)
PPSSPP_CONF_OPTS += -DARM64=ON
PPSSPP_CONF_OPTS += -DUSING_EGL=OFF
PPSSPP_CONF_OPTS += -DUSING_GLES2=ON
endif

# riscv
ifeq ($(BR2_riscv),y)
PPSSPP_CONF_OPTS += -DRISCV64=ON
PPSSPP_CONF_OPTS += -DUSING_EGL=OFF
PPSSPP_CONF_OPTS += -DUSING_GLES2=ON
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
PPSSPP_CONF_OPTS += -DX86_64=ON
endif

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
PPSSPP_DEPENDENCIES += wayland
PPSSPP_CONF_OPTS += -DUSE_WAYLAND_WSI=ON
else
PPSSPP_CONF_OPTS += -DUSE_WAYLAND_WSI=OFF
endif

PPSSPP_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(PPSSPP_TARGET_CFLAGS)"
PPSSPP_CONF_OPTS += -DCMAKE_C_FLAGS="$(PPSSPP_TARGET_CFLAGS)"

define PPSSPP_UPDATE_INCLUDES
	$(SED) 's/unknown/"$(shell echo $(PPSSPP_VERSION) | cut -c 1-7)"/g' $(@D)/git-version.cmake
	$(SED) "s+/opt/vc+$(STAGING_DIR)/usr+g" $(@D)/CMakeLists.txt
endef

define PPSSPP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/$(PPSSPP_TARGET_BINARY) $(TARGET_DIR)/usr/bin/PPSSPP
	rm -rf $(TARGET_DIR)/usr/share/ppsspp
	$(INSTALL) -d $(TARGET_DIR)/usr/share/ppsspp
	cp -r $(@D)/assets $(TARGET_DIR)/usr/share/ppsspp/PPSSPP
	# Fix PSP font for languages like Japanese
	# (font from https://github.com/minoryorg/Noto-Sans-CJK-JP/blob/master/fonts/)
	$(INSTALL) -D -m 0644 $(PPSSPP_PKGDIR)/wqy-microhei.ttc $(TARGET_DIR)/usr/share/ppsspp/PPSSPP/Roboto-Condensed.ttf
endef

PPSSPP_PRE_CONFIGURE_HOOKS += PPSSPP_UPDATE_INCLUDES

$(eval $(cmake-package))
$(eval $(emulator-info-package))
