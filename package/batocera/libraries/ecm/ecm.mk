################################################################################
#
# ecm
#
################################################################################
# Version: Commits on Nov 16, 2026
ECM_VERSION = v6.33.0
ECM_SITE = $(call github,KDE,extra-cmake-modules,$(ECM_VERSION))
ECM_LICENSE = BSD-3-Clause
ECM_LICENSE_FILES = LICENSES/BSD-3-Clause.txt

ECM_INSTALL_STAGING = YES
ECM_INSTALL_TARGET = NO

$(eval $(cmake-package))
