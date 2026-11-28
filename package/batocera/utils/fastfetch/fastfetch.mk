################################################################################
#
# fastfetch
#
################################################################################
# Version: Commits on Nov 28, 2026
FASTFETCH_VERSION = 2.72.0
FASTFETCH_SITE = $(call github,fastfetch-cli,fastfetch,$(FASTFETCH_VERSION))
FASTFETCH_LICENSE = MIT
FASTFETCH_LICENSE_FILES = LICENSE

$(eval $(cmake-package))
