################################################################################
#
# libgme
#
################################################################################
# Version: Commits on Nov 28, 2026
LIBGME_VERSION = 0.6.6
LIBGME_SITE = $(call github,libgme,game-music-emu,$(LIBGME_VERSION))
LIBGME_LICENSE = LGPL-2.1+
LIBGME_LICENSE_FILES = license.txt
LIBGME_DEPENDENCIES = zlib
LIBGME_DEPENDENCIES += host-pkgconf

LIBGME_INSTALL_STAGING = YES

LIBGME_CONF_OPTS += -DGME_ENABLE_UBSAN=OFF
LIBGME_CONF_OPTS += -DGME_ZLIB=ON

define LIBGME_INSTALL_TARGET_CMDS
	cp -a $(@D)/gme/libgme.so* $(TARGET_DIR)/usr/lib/
endef

$(eval $(cmake-package))
