################################################################################
#
# mame-history
#
################################################################################
# Version: Commits on Aug 07, 2026
MAME_HISTORY_VERSION = 289
MAME_HISTORY_SOURCE = history$(MAME_HISTORY_VERSION).zip
MAME_HISTORY_SITE = https://www.arcade-history.com/dats

# mame installs the file, because it empties /usr/bin/mame first
MAME_HISTORY_INSTALL_TARGET = NO

define MAME_HISTORY_EXTRACT_CMDS
	$(UNZIP) -q -o -j $(MAME_HISTORY_DL_DIR)/$(MAME_HISTORY_SOURCE) history/history.xml -d $(@D)
endef

$(eval $(generic-package))
