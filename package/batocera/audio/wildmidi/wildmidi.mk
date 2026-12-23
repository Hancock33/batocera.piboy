################################################################################
#
# wildmidi
#
################################################################################
# Version: Commits on Dec 04, 2026
WILDMIDI_VERSION = wildmidi-0.5.1
WILDMIDI_SITE = $(call github,Mindwerks,wildmidi,$(WILDMIDI_VERSION))
WILDMIDI_LICENSE = LGPL-3.0

WILDMIDI_INSTALL_STAGING = YES

WILDMIDI_CONF_OPTS += -DBUILD_TESTING=OFF
WILDMIDI_CONF_OPTS += -DWANT_PLAYER=OFF
WILDMIDI_CONF_OPTS += -DWANT_STATIC=ON

$(eval $(cmake-package))
