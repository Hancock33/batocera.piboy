################################################################################
#
# fdupes
#
################################################################################
# Version: Commits on Dec 11, 2026
FDUPES_VERSION = v2.5.2
FDUPES_SITE = $(call github,adrianlopezroche,fdupes,$(FDUPES_VERSION))
FDUPES_LICENSE = MIT
FDUPES_LICENSE_FILES = LICENSE

FDUPES_AUTORECONF = YES
# fdupes needs curses.h but full ncurses support is disabled
FDUPES_DEPENDENCIES = ncurses sqlite
FDUPES_DEPENDENCIES += host-pkgconf
FDUPES_CONF_OPTS += --without-ncurses

$(eval $(autotools-package))
