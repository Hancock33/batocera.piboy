################################################################################
#
# eduke32
#
################################################################################
# Version: Commits on Dec 12, 2026
EDUKE32_VERSION = 1ca05156a456ee0a60a6a0cb1c73c814369bea8c
EDUKE32_SITE = https://voidpoint.io/terminx/eduke32/-/archive/$(EDUKE32_VERSION)
EDUKE32_LICENSE = GPL-2.0
EDUKE32_DEPENDENCIES = alsa-lib flac libvpx sdl2
EDUKE32_EMULATOR_INFO = eduke32.emulator.yml ionfury.emulator.yml voidsw.emulator.yml

EDUKE32_VC_REV = "$(shell echo $(EDUKE32_VERSION) | cut -c 1-7)"

EDUKE32_BUILD_ARGS = STARTUP_WINDOW=0
EDUKE32_BUILD_ARGS += HAVE_GTK2=0
EDUKE32_BUILD_ARGS += LTO=0
EDUKE32_BUILD_ARGS += PACKAGE_REPOSITORY=1
EDUKE32_BUILD_ARGS += VC_REV=$(EDUKE32_VC_REV)
EDUKE32_BUILD_ARGS += OPTLEVEL=3
EDUKE32_BUILD_ARGS += LF=""

define EDUKE32_BUILD_CMDS
	$(MAKE) $(TARGET_CONFIGURE_OPTS) $(EDUKE32_BUILD_ARGS) -C $(@D) duke3d
	$(MAKE) $(TARGET_CONFIGURE_OPTS) $(EDUKE32_BUILD_ARGS) -C $(@D) sw
	$(RM) -r $(@D)/obj
	$(MAKE) $(TARGET_CONFIGURE_OPTS) $(EDUKE32_BUILD_ARGS) FURY=1 -C $(@D)
endef

define EDUKE32_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/eduke32 $(TARGET_DIR)/usr/bin/eduke32
	$(INSTALL) -D -m 0755 $(@D)/voidsw  $(TARGET_DIR)/usr/bin/voidsw
	$(INSTALL) -D -m 0755 $(@D)/fury    $(TARGET_DIR)/usr/bin/ionfury

	# evmap config
	$(INSTALL) -D -m 0644 $(EDUKE32_PKGDIR)/ionfury.keys $(TARGET_DIR)/usr/share/evmapy/ionfury.keys
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
