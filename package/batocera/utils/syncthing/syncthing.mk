################################################################################
#
# syncthing
#
################################################################################
# Version: Commits on Dec 29, 2026
SYNCTHING_VERSION = v2.2.1-rc.3
SYNCTHING_SITE = $(call github,syncthing,syncthing,$(SYNCTHING_VERSION))
SYNCTHING_LICENSE = MPL-2.0
SYNCTHING_LICENSE_FILES = LICENSE

SYNCTHING_BUILD_TOOL = $(@D)/build-tool

ifeq ($(BR2_aarch64),y)
# Go may ask for the gold linker on aarch64, which the toolchain may not have
SYNCTHING_GO_ENV += EXTRA_LDFLAGS="-extldflags=-fuse-ld=bfd"
endif

# build.go and the asset generator run on the build host, only the last step is
# for the target. The tags are the ones used for the official builds.
define SYNCTHING_BUILD_CMDS
	cd $(@D) && $(HOST_GO_HOST_ENV) CGO_ENABLED=0 $(GO_BIN) build -buildvcs=false -o $(SYNCTHING_BUILD_TOOL) build.go
	cd $(@D) && $(HOST_GO_HOST_ENV) CGO_ENABLED=0 $(SYNCTHING_BUILD_TOOL) assets
	cd $(@D) && $(HOST_GO_TARGET_ENV) $(SYNCTHING_GO_ENV) $(SYNCTHING_BUILD_TOOL) -goos linux -goarch $(GO_GOARCH) -tags "sqlite_dbstat sqlite_omit_load_extension" -version $(SYNCTHING_VERSION) build
endef

define SYNCTHING_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/syncthing $(TARGET_DIR)/usr/bin/syncthing
	$(INSTALL) -D -m 0755 $(SYNCTHING_PKGDIR)/syncthing $(TARGET_DIR)/usr/share/batocera/services/syncthing
endef

$(eval $(golang-package))
