################################################################################
#
# xenia-edge-xstorage
#
################################################################################
# Version: Commits on Dec 12, 2026
XENIA_EDGE_XSTORAGE_VERSION = f7f5c72f2a9f41d28fef2b927639eaf3102111c3
XENIA_EDGE_XSTORAGE_SITE = $(call github,AdrianCassar,TitleManagedStorageArchiveXbox360,$(XENIA_EDGE_XSTORAGE_VERSION))
XENIA_EDGE_XSTORAGE_DEPENDENCIES = host-python3
XENIA_EDGE_XSTORAGE_INSTALL_STAGING = YES
XENIA_EDGE_XSTORAGE_INSTALL_TARGET = NO

define XENIA_EDGE_XSTORAGE_BUILD_CMDS
	$(HOST_DIR)/bin/python3 $(XENIA_EDGE_XSTORAGE_PKGDIR)/make-index.py $(@D) $(XENIA_EDGE_XSTORAGE_VERSION) $(@D)/xstorage.json
endef

# xenia-edge builds this into its binary
define XENIA_EDGE_XSTORAGE_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 $(@D)/xstorage.json $(STAGING_DIR)/usr/share/xenia-edge/xstorage.json
endef

$(eval $(generic-package))
