################################################################################
#
# iir
#
################################################################################
# Version: Commits on Oct 27, 2026
IIR_VERSION = 1.11.1
IIR_SITE = $(call github,berndporr,iir1,$(IIR_VERSION))
IIR_LICENSE = MIT
IIR_LICENSE_FILES = COPYING

IIR_INSTALL_STAGING = YES

IIR_CONF_OPTS += -DIIR1_BUILD_DEMO=OFF
IIR_CONF_OPTS += -DIIR1_BUILD_TESTING=OFF

$(eval $(cmake-package))
