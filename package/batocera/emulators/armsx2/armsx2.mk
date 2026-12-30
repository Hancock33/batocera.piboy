################################################################################
#
# armsx2
#
################################################################################
# Version: Commits on Dec 30, 2026
ARMSX2_VERSION = nightly-20261230
ARMSX2_SITE = https://github.com/ARMSX2/ARMSX2.git
ARMSX2_SITE_METHOD = git
ARMSX2_GIT_SUBMODULES = YES
ARMSX2_LICENSE = GPL-3.0
ARMSX2_LICENSE_FILES = COPYING.GPLv3
ARMSX2_DEPENDENCIES += alsa-lib dbus fontconfig freetype jpeg kddockwidgets libbacktrace libcurl
ARMSX2_DEPENDENCIES += libpcap libpng lz4 pcsx2-patches plutosvg plutovg qt6base qt6svg
ARMSX2_DEPENDENCIES += qt6tools sdl3 udev webp zlib zstd
ARMSX2_DEPENDENCIES += host-clang host-mold
ARMSX2_EMULATOR_INFO = armsx2.emulator.yml

ARMSX2_SUPPORTS_IN_SOURCE_BUILD = NO

# The bundled cubeb enables its PulseAudio backend when the headers exist
ifeq ($(BR2_PACKAGE_PULSEAUDIO),y)
ARMSX2_DEPENDENCIES += pulseaudio
endif

# Use clang for performance
ARMSX2_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
ARMSX2_CONF_OPTS += -DCMAKE_CXX_COMPILER=$(HOST_DIR)/bin/clang++
ARMSX2_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -march=armv8-a -moutline-atomics -Wno-c++11-narrowing -Wno-narrowing"
ARMSX2_CONF_OPTS += -DCMAKE_C_COMPILER=$(HOST_DIR)/bin/clang
ARMSX2_CONF_OPTS += -DCMAKE_C_FLAGS="$(TARGET_CFLAGS) -march=armv8-a -moutline-atomics"
ARMSX2_CONF_OPTS += -DCMAKE_EXE_LINKER_FLAGS="-Wl,-O1,--as-needed -fuse-ld=mold -lm -lstdc++"
ARMSX2_CONF_OPTS += -DDISABLE_ADVANCE_SIMD=ON
ARMSX2_CONF_OPTS += -DENABLE_TESTS=OFF

# below may not be needed for newer versions
define ARMSX2_FIX_WHOLE_ARCHIVE
	find $(@D) -name "CMakeLists.txt" -exec $(SED) 's|.[<]LINK_LIBRARY:WHOLE_ARCHIVE,\([^>]*\)>|-Wl,--whole-archive \1 -Wl,--no-whole-archive|g' {} +
endef
ARMSX2_PRE_CONFIGURE_HOOKS += ARMSX2_FIX_WHOLE_ARCHIVE

ifeq ($(BR2_PACKAGE_XORG7),y)
ARMSX2_DEPENDENCIES += xlib_libX11 xlib_libXrandr
ARMSX2_CONF_OPTS += -DX11_API=ON
else
ARMSX2_CONF_OPTS += -DX11_API=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_WAYLAND),y)
ARMSX2_DEPENDENCIES += ecm wayland
ARMSX2_CONF_OPTS += -DWAYLAND_API=ON
else
ARMSX2_CONF_OPTS += -DWAYLAND_API=OFF
endif

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
ARMSX2_DEPENDENCIES += libgl
ARMSX2_CONF_OPTS += -DUSE_OPENGL=ON
else
ARMSX2_CONF_OPTS += -DUSE_OPENGL=OFF
endif

ifeq ($(BR2_PACKAGE_BATOCERA_VULKAN),y)
ARMSX2_DEPENDENCIES += shaderc
ARMSX2_CONF_OPTS += -DUSE_VULKAN=ON
else
ARMSX2_CONF_OPTS += -DUSE_VULKAN=OFF
endif

define ARMSX2_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/bin/armsx2-qt $(TARGET_DIR)/usr/armsx2/bin/armsx2-qt
	cp -pr  $(@D)/bin/resources $(TARGET_DIR)/usr/armsx2/bin/
	cp -pr  $(@D)/buildroot-build/bin/translations $(TARGET_DIR)/usr/armsx2/bin/
	cp -pr $(ARMSX2_PKGDIR)/textures $(ARMSX2_PKGDIR)/crosshairs $(TARGET_DIR)/usr/armsx2/bin/resources/
	# use our SDL config
	rm -f $(TARGET_DIR)/usr/armsx2/bin/resources/game_controller_db.txt
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
