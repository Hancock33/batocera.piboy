################################################################################
#
# fastfetch
#
################################################################################
# Version: Commits on Dec 19, 2026
FASTFETCH_VERSION = 2.73.1
FASTFETCH_SITE = $(call github,fastfetch-cli,fastfetch,$(FASTFETCH_VERSION))
FASTFETCH_LICENSE = MIT
FASTFETCH_LICENSE_FILES = LICENSE

$(eval $(cmake-package))
