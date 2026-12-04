################################################################################
#
# ecm
#
################################################################################
# Version: Commits on Nov 16, 2026
ECM_VERSION = v6.33.0-rc1
ECM_SITE = $(call github,KDE,extra-cmake-modules,$(ECM_VERSION))
ECM_LICENSE = BSD-3-Clause
ECM_LICENSE_FILES = LICENSES/BSD-3-Clause.txt
ECM_INSTALL_STAGING = YES
ECM_INSTALL_TARGET = NO

ECM_CONF_OPTS += -DBUILD_TESTING=OFF
ECM_CONF_OPTS += -DBUILD_HTML_DOCS=OFF
ECM_CONF_OPTS += -DBUILD_MAN_DOCS=OFF
ECM_CONF_OPTS += -DBUILD_QTHELP_DOCS=OFF

$(eval $(cmake-package))
