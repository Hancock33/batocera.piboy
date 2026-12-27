################################################################################
#
# ntfs-plus
#
################################################################################
# Version: Commits on Oct 16, 2025
NTFS_PLUS_VERSION = 1.0.0
NTFS_PLUS_SITE = $(call github,ntfsprogs-plus,ntfsprogs-plus,$(NTFS_PLUS_VERSION))
NTFS_PLUS_LICENSE = GPL-2.0+, LGPL-2.0+
NTFS_PLUS_LICENSE_FILES = COPYING COPYING.LIB
# configure.ac always needs the m4 macro from libgcrypt
NTFS_PLUS_DEPENDENCIES = libgcrypt
NTFS_PLUS_DEPENDENCIES += host-pkgconf

# both install mkntfs, ntfsresize and others, ours must be installed last
ifeq ($(BR2_PACKAGE_NTFS_3G_NTFSPROGS),y)
NTFS_PLUS_DEPENDENCIES += ntfs-3g
endif

NTFS_PLUS_CONF_OPTS += --disable-ldconfig
NTFS_PLUS_AUTORECONF = YES

ifeq ($(BR2_PACKAGE_UTIL_LINUX_LIBUUID),y)
NTFS_PLUS_DEPENDENCIES += util-linux
endif

ifeq ($(BR2_PACKAGE_NTFS_PLUS_ENCRYPTED),y)
NTFS_PLUS_CONF_ENV += LIBGCRYPT_CONFIG=$(STAGING_DIR)/usr/bin/libgcrypt-config
NTFS_PLUS_CONF_OPTS += --enable-crypto
NTFS_PLUS_DEPENDENCIES += gnutls
else
NTFS_PLUS_CONF_OPTS += --disable-crypto
endif

$(eval $(autotools-package))
