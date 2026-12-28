################################################################################
#
# jazz2-native
#
################################################################################
# Version: Commits on Dec 27, 2026
JAZZ2_NATIVE_VERSION = 3088c004a7ec13151281f4256e1f9fc66159f586
JAZZ2_NATIVE_SITE = $(call github,deathkiller,jazz2-native,$(JAZZ2_NATIVE_VERSION))
JAZZ2_NATIVE_LICENSE = GPL-3.0
JAZZ2_NATIVE_LICENSE_FILES = LICENSE
JAZZ2_NATIVE_DEPENDENCIES += libcurl libopenmpt libvorbis mpg123 openal openssl
JAZZ2_NATIVE_DEPENDENCIES += sdl2 zlib
JAZZ2_NATIVE_EMULATOR_INFO = jazz2-native.emulator.yml

JAZZ2_NATIVE_SUPPORTS_IN_SOURCE_BUILD = NO

JAZZ2_NATIVE_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
JAZZ2_NATIVE_CONF_OPTS += -DNCINE_DOWNLOAD_DEPENDENCIES=OFF
JAZZ2_NATIVE_CONF_OPTS += -DNCINE_LINUX_PACKAGE="jazz2"

ifeq ($(BR2_PACKAGE_XORG7)$(BR2_PACKAGE_HAS_LIBGL),yy)
JAZZ2_NATIVE_DEPENDENCIES += libgl libglew libglfw
JAZZ2_NATIVE_CONF_OPTS += -DNCINE_PREFERRED_BACKEND=GLFW
else
JAZZ2_NATIVE_CONF_OPTS += -DNCINE_PREFERRED_BACKEND=SDL2
JAZZ2_NATIVE_CONF_OPTS += -DNCINE_RHI_GL_PROFILE=ES3
endif

$(eval $(cmake-package))
$(eval $(emulator-info-package))
