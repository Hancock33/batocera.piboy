################################################################################
#
# moonlight-qt
#
################################################################################
# Version: Commits on Dec 30, 2026
MOONLIGHT_QT_VERSION = d38b7c7ec08c4cb260dfdfc543cfa82f45bb5786
MOONLIGHT_QT_SITE = https://github.com/moonlight-stream/moonlight-qt
MOONLIGHT_QT_SITE_METHOD = git
MOONLIGHT_QT_GIT_SUBMODULES = YES
MOONLIGHT_QT_LICENSE = GPL-3.0
MOONLIGHT_QT_DEPENDENCIES = expat ffmpeg moonlight-common openssl opus qt6base qt6declarative qt6svg
MOONLIGHT_QT_DEPENDENCIES += sdl2 sdl2_ttf
MOONLIGHT_QT_DEPENDENCIES += host-pkgconf

MOONLIGHT_QT_CONF_OPTS += PREFIX=/usr
MOONLIGHT_QT_CONF_OPTS += QMAKE_CC=$(TARGET_CC)
MOONLIGHT_QT_CONF_OPTS += QMAKE_CFLAGS+="$(TARGET_CFLAGS)"
MOONLIGHT_QT_CONF_OPTS += QMAKE_CXX=$(TARGET_CXX)
MOONLIGHT_QT_CONF_OPTS += QMAKE_CXXFLAGS+="$(TARGET_CXXFLAGS)"
MOONLIGHT_QT_CONF_OPTS += QMAKE_LINK=$(TARGET_CXX)

ifeq ($(BR2_PACKAGE_HAS_LIBEGL),y)
MOONLIGHT_QT_DEPENDENCIES += libegl
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
MOONLIGHT_QT_DEPENDENCIES += libgl
endif

ifeq ($(BR2_PACKAGE_LIBDRM),y)
MOONLIGHT_QT_DEPENDENCIES += libdrm
else
MOONLIGHT_QT_CONF_OPTS += CONFIG+=disable-libdrm
endif

ifeq ($(BR2_PACKAGE_LIBVA),y)
MOONLIGHT_QT_DEPENDENCIES += libva
else
MOONLIGHT_QT_CONF_OPTS += CONFIG+=disable-libva
endif

ifeq ($(BR2_PACKAGE_LIBVA_INTEL_DRIVER),y)
MOONLIGHT_QT_DEPENDENCIES += intel-mediadriver libva-intel-driver
endif
ifeq ($(BR2_PACKAGE_LIBVDPAU),y)
MOONLIGHT_QT_DEPENDENCIES += libvdpau
else
MOONLIGHT_QT_CONF_OPTS += CONFIG+=disable-libvdpau
endif

ifeq ($(BR2_PACKAGE_XORG7),y)
MOONLIGHT_QT_DEPENDENCIES += libxkbcommon xlib_libX11
else
MOONLIGHT_QT_CONF_OPTS += CONFIG+=disable-x11
endif

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
MOONLIGHT_QT_DEPENDENCIES += qt6wayland wayland wayland-protocols
else
MOONLIGHT_QT_CONF_OPTS += CONFIG+=disable-wayland
endif

# The Vulkan renderer is not used on the Raspberry Pi. Disable it explicitly, or
# qmake enables it whenever another package has already installed libplacebo.
ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN):$(BR2_PACKAGE_BATOCERA_RPI_ANY),y:)
MOONLIGHT_QT_DEPENDENCIES += libplacebo vulkan-headers vulkan-loader
else
MOONLIGHT_QT_CONF_OPTS += CONFIG+=disable-libplacebo
endif

ifneq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
MOONLIGHT_QT_CONF_OPTS += CONFIG+=gpuslow
endif

MOONLIGHT_QT_CONF_OPTS += CONFIG+=embedded

MOONLIGHT_QT_CONF_OPTS += moonlight-qt.pro

# The file "qt6.conf" can be used to override the hard-coded paths that are
# compiled into the Qt library. We need it to make "qmake" relocatable and
# tweak the per-package install paths
define MOONLIGHT_QT_INSTALL_QT_CONF
	rm -f $(HOST_DIR)/bin/qt6.conf
	sed -e "s|@@HOST_DIR@@|$(HOST_DIR)|" -e "s|@@STAGING_DIR@@|$(STAGING_DIR)|" \
		$(MOONLIGHT_QT_PKGDIR)/qt.conf.in > $(HOST_DIR)/bin/qt6.conf
endef

MOONLIGHT_QT_PRE_CONFIGURE_HOOKS += MOONLIGHT_QT_INSTALL_QT_CONF

define MOONLIGHT_QT_CONFIGURE_CMDS
	cd $(@D) && \
	$(TARGET_MAKE_ENV) $(MOONLIGHT_QT_CONF_ENV) \
	$(HOST_DIR)/bin/qmake6 -spec devices/linux-generic-g++ $(MOONLIGHT_QT_CONF_OPTS)
endef

define MOONLIGHT_QT_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MOONLIGHT_QT_MAKE_ENV) $(MAKE) -C $(@D)
endef

define MOONLIGHT_QT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/app/moonlight $(TARGET_DIR)/usr/bin/moonlight-qt
	$(INSTALL) -D -m 0755 $(MOONLIGHT_QT_PKGDIR)/batocera-moonlight $(TARGET_DIR)/usr/bin/batocera-moonlight
endef

$(eval $(generic-package))
