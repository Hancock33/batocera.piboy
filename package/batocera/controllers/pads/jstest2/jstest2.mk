################################################################################
#
# jstest2
#
################################################################################
# Version: Commits on Nov 20, 2026
JSTEST2_VERSION = 3f4933865fb0e01c789bc78d3b42eb8626790294
JSTEST2_SITE = $(call github,Grumbel,sdl-jstest,$(JSTEST2_VERSION))
JSTEST2_LICENSE = GPL-3.0+
JSTEST2_DEPENDENCIES = ncurses sdl2 sdl3

define JSTEST2_GAMECONTROLLER_DB
	rm -f $(TARGET_DIR)/usr/share/sdl-jstest/gamecontrollerdb.txt
	ln -sf /usr/share/gamecontrollerdb.txt $(TARGET_DIR)/usr/share/sdl-jstest/gamecontrollerdb.txt
endef

JSTEST2_POST_INSTALL_TARGET_HOOKS += JSTEST2_GAMECONTROLLER_DB

$(eval $(cmake-package))
