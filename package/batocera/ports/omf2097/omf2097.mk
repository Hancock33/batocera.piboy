################################################################################
#
# omf2097
#
################################################################################
# Version: Commits on Dec 19, 2026
OMF2097_VERSION = 16f10739e8a11cc216106c19fa280dd59062df7b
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

define OMF2097_POST_PROCESS
	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(OMF2097_PKGDIR)/omf2097.keys
endef

OMF2097_POST_INSTALL_TARGET_HOOKS += OMF2097_POST_PROCESS

$(eval $(cmake-package))
$(eval $(host-cmake-package))
$(eval $(emulator-info-package))
