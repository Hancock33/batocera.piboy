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
DHEWM3_DEPENDENCIES = libbacktrace libcurl openal sdl3
DHEWM3_EMULATOR_INFO = dhewm3.emulator.yml

DHEWM3_SUPPORTS_IN_SOURCE_BUILD = NO
DHEWM3_SUBDIR = neo

# dhewm3 links CURL_LIBRARY, which curl's own CMake config doesn't set
DHEWM3_CONF_OPTS += -DCURL_NO_CURL_CMAKE=ON
DHEWM3_CONF_OPTS += -DSDL2=OFF
DHEWM3_CONF_OPTS += -DSDL3=ON

$(eval $(cmake-package))
$(eval $(emulator-info-package))
