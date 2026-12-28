################################################################################
#
# umtool
#
################################################################################
# Version: Commits on Dec 10, 2026
UMTOOL_VERSION = 8585b7c5c74058aade9e5af753af887d751eed0d
UMTOOL_SITE = $(call github,katie-snow,Ultimarc-linux,$(UMTOOL_VERSION))
UMTOOL_LICENSE = GPL-2.0
UMTOOL_DEPENDENCIES = json-c libtool libusb udev

UMTOOL_CONF_OPTS += --disable-shared
UMTOOL_AUTORECONF = YES

define UMTOOL_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/umtool/umtool $(TARGET_DIR)/usr/bin/umtool

	# out-of-the-box configs
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/umtool $(@D)/src/umtool/*.json

	# udev rule
	$(INSTALL) -D -m 0644 $(@D)/21-ultimarc.rules $(TARGET_DIR)/etc/udev/rules.d/99-umtool.rules
endef

$(eval $(autotools-package))
