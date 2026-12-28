################################################################################
#
# asio
#
################################################################################
# Version: Commits on Dec 19, 2026
ASIO_VERSION = asio-1-40-0
ASIO_SITE = $(call github,chriskohlhoff,asio,$(ASIO_VERSION))
ASIO_LICENSE = BSL-1.0
ASIO_LICENSE_FILES = LICENSE_1_0.txt

ASIO_AUTORECONF = YES
ASIO_INSTALL_STAGING = YES
ASIO_INSTALL_TARGET = NO

# header-only, src only holds the examples and tests
ASIO_MAKE_OPTS = SUBDIRS=include
ASIO_INSTALL_STAGING_OPTS = DESTDIR=$(STAGING_DIR) SUBDIRS=include install

$(eval $(autotools-package))
