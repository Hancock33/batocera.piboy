################################################################################
#
# clevis
#
################################################################################
# Version: Commits on Dec 17, 2026
CLEVIS_VERSION = c2bbb0c856ec5956f0d4bc54ecaa245e9a8439e1
CLEVIS_SITE = $(call github,latchset,clevis,$(CLEVIS_VERSION))
CLEVIS_LICENSE = GPL-3.0
CLEVIS_LICENSE_FILES = COPYING
CLEVIS_DEPENDENCIES = cryptsetup jansson jose libcurl luksmeta openssl tpm2-tools
CLEVIS_DEPENDENCIES += host-cryptsetup

$(eval $(meson-package))
