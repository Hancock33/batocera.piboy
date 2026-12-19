################################################################################
#
# amiberry
#
################################################################################
# Version: Commits on Dec 18, 2026
AMIBERRY_VERSION = v8.6.0
AMIBERRY_SITE = $(call github,BlitterStudio,amiberry,$(AMIBERRY_VERSION))
AMIBERRY_LICENSE = GPL-3.0
AMIBERRY_DEPENDENCIES += flac json-for-modern-cpp libcurl libmpeg2 libpcap libpng libportmidi
AMIBERRY_DEPENDENCIES += libserialport libxml2 mpg123 sdl3 sdl3_image sdl3_ttf zlib
AMIBERRY_EMULATOR_INFO = amiberry.emulator.yml

AMIBERRY_SUPPORTS_IN_SOURCE_BUILD = NO

AMIBERRY_CONF_OPTS += -DCMAKE_C_COMPILER=$(TARGET_CC)
AMIBERRY_CONF_OPTS += -DCMAKE_CXX_COMPILER=$(TARGET_CXX)
AMIBERRY_CONF_OPTS += -DWITH_LTO=ON

ifeq ($(BR2_PACKAGE_LIBGLEW)$(BR2_PACKAGE_LIBGLU),yy)
AMIBERRY_DEPENDENCIES += libglew libglu
AMIBERRY_CONF_OPTS += -DUSE_OPENGL=ON
else
AMIBERRY_CONF_OPTS += -DUSE_OPENGL=OFF
endif

ifeq ($(BR2_PACKAGE_FFMPEG),y)
AMIBERRY_DEPENDENCIES += ffmpeg
AMIBERRY_CONF_OPTS += -DUSE_FFMPEG=ON
else
AMIBERRY_CONF_OPTS += -DUSE_FFMPEG=OFF
endif

ifeq ($(BR2_PACKAGE_LIBOPENSSL),y)
AMIBERRY_DEPENDENCIES += openssl
AMIBERRY_CONF_OPTS += -DUSE_ZZ9000_CRYPTO=ON
else
AMIBERRY_CONF_OPTS += -DUSE_ZZ9000_CRYPTO=OFF
endif

define AMIBERRY_INSTALL_TARGET_CMDS
	# install binary
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/amiberry $(TARGET_DIR)/usr/bin/amiberry

	# Copy AROS (open source alternative BIOS)
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/batocera/datainit/bios/amiga $(@D)/buildroot-build/roms/aros-ext.bin $(@D)/buildroot-build/roms/aros-rom.bin

	# Copy data and whdboot folders
	$(INSTALL) -d $(TARGET_DIR)/usr/share/amiberry
	cp -pr $(@D)/buildroot-build/whdboot $(TARGET_DIR)/usr/share/amiberry/
	cp -pr $(@D)/buildroot-build/data $(TARGET_DIR)/usr/share/amiberry/
endef

define AMIBERRY_EVMAP
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(AMIBERRY_PKGDIR)/controllers/*.amiberry.keys
endef

AMIBERRY_POST_INSTALL_TARGET_HOOKS = AMIBERRY_EVMAP

$(eval $(cmake-package))
$(eval $(emulator-info-package))
