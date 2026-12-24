################################################################################
#
# libportmidi
#
################################################################################
# Version: Commits on Dec 02, 2025
LIBPORTMIDI_VERSION = v2.0.8
LIBPORTMIDI_SITE = $(call github,PortMidi,portmidi,$(LIBPORTMIDI_VERSION))
LIBPORTMIDI_LICENSE = MIT
LIBPORTMIDI_LICENSE_FILES = license.txt
LIBPORTMIDI_DEPENDENCIES = alsa-lib

LIBPORTMIDI_SUPPORTS_IN_SOURCE_BUILD = NO
LIBPORTMIDI_INSTALL_STAGING = YES

$(eval $(cmake-package))
