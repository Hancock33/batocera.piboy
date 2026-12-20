################################################################################
#
# batocera-userdatainit
#
################################################################################
# Version: Commits on Jul 08, 2023
BATOCERA_USERDATAINIT_VERSION = 1.0
BATOCERA_USERDATAINIT_SOURCE =
BATOCERA_USERDATAINIT_LICENSE = GPL

define BATOCERA_USERDATAINIT_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera
	rsync -a $(BATOCERA_USERDATAINIT_PKGDIR)/datainit/ $(TARGET_DIR)/usr/share/batocera/datainit/
endef

$(eval $(generic-package))
