################################################################################
#
# ecwolf
#
################################################################################
# Version: Commits on Nov 08, 2026
ECWOLF_VERSION = 8fbaf4e47c2e0314840bed557287bd505c80d7ce
ECWOLF_SITE = https://github.com/ECWolfEngine/ECWolf.git
ECWOLF_SITE_METHOD = git
ECWOLF_GIT_SUBMODULES = YES
ECWOLF_LICENSE = Non-commercial
ECWOLF_DEPENDENCIES = bzip2 jpeg sdl2 sdl2_mixer sdl2_net zlib
ECWOLF_DEPENDENCIES += host-ecwolf
ECWOLF_EMULATOR_INFO = ecwolf.emulator.yml

ECWOLF_SUPPORTS_IN_SOURCE_BUILD = YES

HOST_ECWOLF_CONF_OPTS += -DTOOLS_ONLY=ON

ECWOLF_CONF_OPTS += -DFORCE_CROSSCOMPILE=ON
ECWOLF_CONF_OPTS += -DGPL=ON
ECWOLF_CONF_OPTS += -DIMPORT_EXECUTABLES="$(HOST_ECWOLF_BUILDDIR)/ImportExecutables.cmake"
ECWOLF_CONF_OPTS += -DNO_GTK=ON

define ECWOLF_CROSS
	$(HOST_ECWOLF_BUILDDIR)/deps/gdtoa/arithchk > $(@D)/deps/gdtoa/arith.h
	$(HOST_ECWOLF_BUILDDIR)/deps/gdtoa/qnan > $(@D)/deps/gdtoa/gd_qnan.h
endef
ECWOLF_PRE_CONFIGURE_HOOKS += ECWOLF_CROSS

define ECWOLF_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/bin
	$(INSTALL) -d $(TARGET_DIR)/usr/share/ecwolf
	$(INSTALL) -D -m 0755 $(@D)/ecwolf $(TARGET_DIR)/usr/share/ecwolf/ecwolf
	$(TARGET_STRIP) $(TARGET_DIR)/usr/share/ecwolf/ecwolf
	$(INSTALL) -D -m 0644 $(@D)/ecwolf.pk3 $(TARGET_DIR)/usr/share/ecwolf/ecwolf.pk3
	ln -sf /usr/share/ecwolf/ecwolf $(TARGET_DIR)/usr/bin/ecwolf

	# evmap config
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(ECWOLF_PKGDIR)/ecwolf.keys
endef

$(eval $(cmake-package))
$(eval $(host-cmake-package))
$(eval $(emulator-info-package))
