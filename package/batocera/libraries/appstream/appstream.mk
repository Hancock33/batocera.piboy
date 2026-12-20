################################################################################
#
# appstream
#
################################################################################
# Version: Commits on Dec 20, 2026
APPSTREAM_VERSION = v1.2.4
APPSTREAM_SITE = $(call github,ximion,appstream,$(APPSTREAM_VERSION))
APPSTREAM_LICENSE = LGPL-2.1+
APPSTREAM_LICENSE_FILES = COPYING
APPSTREAM_DEPENDENCIES = libcurl libfyaml libglib2 libxml2 libxmlb
APPSTREAM_DEPENDENCIES += host-gperf host-pkgconf
APPSTREAM_DEPENDENCIES += $(TARGET_NLS_DEPENDENCIES)

APPSTREAM_INSTALL_STAGING = YES

APPSTREAM_CONF_OPTS = -Dstemming=false -Dsystemd=false -Dvapi=false -Dqt=false
APPSTREAM_CONF_OPTS += -Dcompose=false -Dblake3-support=false -Dbash-completion=false
APPSTREAM_CONF_OPTS += -Ddocs=false -Dapidocs=false -Dinstall-docs=false -Dman=false
APPSTREAM_CONF_OPTS += -Dgir=false -Dtools=false -Ddisplay-detection=none

ifeq ($(BR2_PACKAGE_ZSTD),y)
APPSTREAM_CONF_OPTS += -Dzstd-support=true
APPSTREAM_DEPENDENCIES += zstd
else
APPSTREAM_CONF_OPTS += -Dzstd-support=false
endif

$(eval $(meson-package))
$(eval $(host-meson-package))
