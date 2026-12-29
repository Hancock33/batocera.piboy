################################################################################
#
# wlrctl
#
################################################################################
# Version: Commits on Sept 02, 2026
WLRCTL_VERSION = c6bc60820bb8786c7509e651bcae9393a738f180
WLRCTL_SOURCE = $(WLRCTL_VERSION).tar.gz
WLRCTL_SITE = https://git.sr.ht/~brocellous/wlrctl/archive
WLRCTL_LICENSE = MIT
WLRCTL_DEPENDENCIES = libxkbcommon wayland

WLRCTL_CONF_OPTS += -Dzsh-completions=false

$(eval $(meson-package))
