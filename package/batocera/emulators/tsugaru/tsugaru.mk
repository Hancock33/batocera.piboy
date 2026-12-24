################################################################################
#
# tsugaru
#
################################################################################
# Version: Commits on Dec 21, 2026
TSUGARU_VERSION = 778cfd689891dbc055a0403b5ea31cc10bae3410
TSUGARU_SITE = $(call github,captainys,TOWNSEMU,$(TSUGARU_VERSION))
TSUGARU_LICENSE = GPL-2.0
TSUGARU_DEPENDENCIES = alsa-lib libgl libglu xlib_libX11
TSUGARU_EMULATOR_INFO = tsugaru.emulator.yml

TSUGARU_SUPPORTS_IN_SOURCE_BUILD = NO
TSUGARU_SUBDIR = src

TSUGARU_CONF_OPTS += -DBUILD_SHARED_LIBS=FALSE

define TSUGARU_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/buildroot-build/main_cui/Tsugaru_CUI $(TARGET_DIR)/usr/bin/Tsugaru_CUI
	# evmapy
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/evmapy $(TSUGARU_PKGDIR)/fmtowns.keys
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
