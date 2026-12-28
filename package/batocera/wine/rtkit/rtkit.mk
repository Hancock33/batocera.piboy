################################################################################
#
# rtkit
#
################################################################################
# Version: Commits on Dec 11, 2025
RTKIT_VERSION = v0.14
RTKIT_SITE = https://gitlab.freedesktop.org/pipewire/rtkit/-/archive/$(RTKIT_VERSION)
RTKIT_LICENSE = GPL-3.0+ (daemon), MIT (client library)
RTKIT_DEPENDENCIES = dbus libcap polkit
RTKIT_DEPENDENCIES += host-xxd

RTKIT_CONF_OPTS += -Dinstalled_tests=false

define RTKIT_USERS
	rtkit -1 rtkit -1 * - - - Realtime Policy and Watchdog Daemon
endef

$(eval $(meson-package))
