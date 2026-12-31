################################################################################
#
# omf2097
#
################################################################################
# Version: Commits on Dec 24, 2026
OMF2097_VERSION = 5020ef34cefc0f97815966b76ea9a522cc640c14
OMF2097_SITE = $(call github,omf2097,openomf,$(OMF2097_VERSION))
OMF2097_LICENSE = MIT
OMF2097_DEPENDENCIES = enet libconfuse libepoxy libpng libxmp opusfile sdl2 sdl2_mixer
OMF2097_DEPENDENCIES += zlib
OMF2097_DEPENDENCIES += host-omf2097
OMF2097_EMULATOR_INFO = omf2097.emulator.yml

OMF2097_SUPPORTS_IN_SOURCE_BUILD = NO

OMF2097_CONF_OPTS += -DOMF_COMMAND_WRAPPER=$(HOST_OMF2097_BUILDDIR)/languagetool
OMF2097_CONF_OPTS += -DUSE_MINIUPNPC=OFF
OMF2097_CONF_OPTS += -DUSE_NATPMP=OFF
HOST_OMF2097_CONF_OPTS += -DUSE_MINIUPNPC=OFF
HOST_OMF2097_CONF_OPTS += -DUSE_NATPMP=OFF
HOST_OMF2097_CONF_OPTS += -DUSE_TOOLS=ON

# The target package uses the build directory of the host package
HOST_OMF2097_SDK_STAMPS = NO

$(eval $(cmake-package))
$(eval $(host-cmake-package))
$(eval $(emulator-info-package))
