################################################################################
#
# shadps4-qtlauncher
#
################################################################################
# Version: Commits on Dec 31, 2026
SHADPS4_QTLAUNCHER_VERSION = 806b4d039d1064fbcf7960451b4058f11b0dd550
SHADPS4_QTLAUNCHER_SITE = https://github.com/shadps4-emu/shadps4-qtlauncher.git
SHADPS4_QTLAUNCHER_SITE_METHOD = git
SHADPS4_QTLAUNCHER_GIT_SUBMODULES = YES
SHADPS4_QTLAUNCHER_LICENSE = GPL-2.0+
SHADPS4_QTLAUNCHER_LICENSE_FILES = LICENSE
SHADPS4_QTLAUNCHER_DEPENDENCIES += fmt openal openssl qt6base qt6multimedia
SHADPS4_QTLAUNCHER_DEPENDENCIES += qt6svg qt6tools sdl3 vulkan-headers

SHADPS4_QTLAUNCHER_SUPPORTS_IN_SOURCE_BUILD = NO

SHADPS4_QTLAUNCHER_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
SHADPS4_QTLAUNCHER_CONF_OPTS += -DENABLE_UPDATER=OFF

$(eval $(cmake-package))
