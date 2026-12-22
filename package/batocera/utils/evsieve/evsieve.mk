################################################################################
#
# evsieve
#
################################################################################
# Version: Commits on Aug 22, 2026
EVSIEVE_VERSION = 22e8354465312b64ed002c1eec92da0bede74ae3
EVSIEVE_SITE = $(call github,KarsMulder,evsieve,$(EVSIEVE_VERSION))
EVSIEVE_LICENSE = GPL-2.0
EVSIEVE_LICENSE_FILES = COPYING
EVSIEVE_DEPENDENCIES = libevdev
EVSIEVE_DEPENDENCIES += host-rustc

EVSIEVE_ARGS_FOR_BUILD = -L $(STAGING_DIR) -Wl,-rpath,$(STAGING_DIR)
EVSIEVE_CARGO_ENV = CARGO_HOME=$(HOST_DIR)/share/cargo RUSTFLAGS='$(addprefix -C linker=$(TARGET_CC) -C link-args=,$(EVSIEVE_ARGS_FOR_BUILD))'

EVSIEVE_BIN_DIR = target/$(RUSTC_TARGET_NAME)/release

EVSIEVE_CARGO_OPTS = --release
EVSIEVE_CARGO_OPTS += --target=$(RUSTC_TARGET_NAME)
EVSIEVE_CARGO_OPTS += --manifest-path=$(@D)/Cargo.toml

define EVSIEVE_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(EVSIEVE_CARGO_ENV) cargo build $(EVSIEVE_CARGO_OPTS)
endef

define EVSIEVE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/$(EVSIEVE_BIN_DIR)/evsieve $(TARGET_DIR)/usr/bin/evsieve
	$(INSTALL) -D -m 0755 $(EVSIEVE_PKGDIR)/evsieve-merge-devices $(TARGET_DIR)/usr/bin/evsieve-merge-devices
	$(INSTALL) -D -m 0755 $(EVSIEVE_PKGDIR)/evsieve-helper $(TARGET_DIR)/usr/bin/evsieve-helper
	$(INSTALL) -D -m 0755 $(EVSIEVE_PKGDIR)/evsieve-decode-virtual-address $(TARGET_DIR)/usr/bin/evsieve-decode-virtual-address
endef

$(eval $(generic-package))
