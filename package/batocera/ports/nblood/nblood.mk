################################################################################
#
# nblood
#
################################################################################
# Version: Commits on Dec 12, 2026
NBLOOD_VERSION = r14397
NBLOOD_SOURCE = $(NBLOOD_VERSION).tar.gz
NBLOOD_SITE = $(call github,NBlood,NBlood,$(NBLOOD_VERSION))
NBLOOD_LICENSE = GPL-3.0
NBLOOD_DEPENDENCIES = alsa-lib flac libvpx sdl2
NBLOOD_EMULATOR_INFO = nblood.emulator.yml pcexhumed.emulator.yml rednukem.emulator.yml

NBLOOD_VC_REV = "$(shell echo $(NBLOOD_VERSION) | cut -c 1-7)"

NBLOOD_BUILD_ARGS += HAVE_GTK2=0
NBLOOD_BUILD_ARGS += LF=""
NBLOOD_BUILD_ARGS += LTO=0
NBLOOD_BUILD_ARGS += OPTLEVEL=3
NBLOOD_BUILD_ARGS += PACKAGE_REPOSITORY=1
NBLOOD_BUILD_ARGS += VC_REV=$(NBLOOD_VC_REV)
NBLOOD_BUILD_ARGS += STARTUP_WINDOW=0

define NBLOOD_BUILD_CMDS
	$(MAKE) $(TARGET_CONFIGURE_OPTS)  $(NBLOOD_BUILD_ARGS) -C $(@D) blood
	$(MAKE) $(TARGET_CONFIGURE_OPTS)  $(NBLOOD_BUILD_ARGS) -C $(@D) exhumed
	$(MAKE) $(TARGET_CONFIGURE_OPTS)  $(NBLOOD_BUILD_ARGS) -C $(@D) rr
	#$(MAKE) $(TARGET_CONFIGURE_OPTS) $(NBLOOD_BUILD_ARGS) -C $(@D) sw
	#$(MAKE) $(TARGET_CONFIGURE_OPTS) $(NBLOOD_BUILD_ARGS) -C $(@D) tekwar
	#$(MAKE) $(TARGET_CONFIGURE_OPTS) $(NBLOOD_BUILD_ARGS) -C $(@D) witchaven
endef

define NBLOOD_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/evmapy
	$(INSTALL) -D -m 0644 $(NBLOOD_PKGDIR)/*.keys $(TARGET_DIR)/usr/share/evmapy

	$(INSTALL) -m 0755 $(@D)/nblood      $(TARGET_DIR)/usr/bin/nblood
	$(INSTALL) -m 0755 $(@D)/pcexhumed   $(TARGET_DIR)/usr/bin/pcexhumed
	$(INSTALL) -m 0755 $(@D)/rednukem    $(TARGET_DIR)/usr/bin/rednukem

	# widescreen art, each program looks for its own file here
	$(INSTALL) -D -m 0644 $(@D)/nblood.pk3 $(TARGET_DIR)/usr/share/games/nblood/nblood.pk3
	$(INSTALL) -D -m 0644 $(@D)/pcexhumed.pk3 $(TARGET_DIR)/usr/share/games/pcexhumed/pcexhumed.pk3
	$(INSTALL) -D -m 0644 $(@D)/dn64widescreen.pk3 $(TARGET_DIR)/usr/share/games/rednukem/dn64widescreen.pk3

	#$(INSTALL) -m 0755 $(@D)/voidsw     $(TARGET_DIR)/usr/bin/voidsw
	#$(INSTALL) -m 0755 $(@D)/etekwar    $(TARGET_DIR)/usr/bin/tekwar
	#$(INSTALL) -m 0755 $(@D)/ewitchaven $(TARGET_DIR)/usr/bin/witchaven
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
