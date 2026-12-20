################################################################################
#
# dhewm3
#
################################################################################
# Version: Commits on Jun 08, 2026
DHEWM3_VERSION = 1.5.5
DHEWM3_SITE = $(call github,dhewm,dhewm3,$(DHEWM3_VERSION))
DHEWM3_LICENSE = GPL-3.0
DHEWM3_LICENSE_FILES = COPYING.txt
DHEWM3_DEPENDENCIES = libcurl libogg libvorbis openal sdl3 zlib
DHEWM3_DEPENDENCIES += host-libjpeg
DHEWM3_EMULATOR_INFO = dhewm3.emulator.yml

DHEWM3_SUPPORTS_IN_SOURCE_BUILD = NO
DHEWM3_SUBDIR = neo

DHEWM3_CONF_OPTS += -DSDL2=OFF
DHEWM3_CONF_OPTS += -DSDL3=ON

$(eval $(cmake-package))
$(eval $(emulator-info-package))
