################################################################################
#
# 7zip
#
################################################################################
# Version: Commits on Nov 07, 2026
7ZIP_VERSION = 26.06
7ZIP_SOURCE = 7z$(subst .,,$(7ZIP_VERSION))-src.tar.xz
7ZIP_SITE = https://github.com/ip7z/7zip/releases/download/$(7ZIP_VERSION)
7ZIP_LICENSE = LGPL-2.1+ with unRAR restriction
7ZIP_LICENSE_FILES = DOC/License.txt

7ZIP_CPE_ID_VENDOR = 7-zip
7ZIP_STRIP_COMPONENTS = 0

7ZIP_P7A_TARGET = $(@D)/CPP/7zip/Bundles/Alone
7ZIP_P7A_FILE = 7za
7ZIP_P7R_TARGET = $(@D)/CPP/7zip/Bundles/Alone7z
7ZIP_P7R_FILE = 7zr

define 7ZIP_SET_OPTIMIZATION
	$(SED) "s|-O2|$(TARGET_OPTIMIZATION)|g" $(@D)/CPP/7zip/7zip_gcc.mak
endef
7ZIP_POST_PATCH_HOOKS += 7ZIP_SET_OPTIMIZATION

define 7ZIP_BUILD_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(7ZIP_P7A_TARGET) -f makefile.gcc LDFLAGS="$(TARGET_LDFLAGS)"
	$(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(7ZIP_P7R_TARGET) -f makefile.gcc LDFLAGS="$(TARGET_LDFLAGS)"
endef

define 7ZIP_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(7ZIP_P7A_TARGET)/_o/$(7ZIP_P7A_FILE) $(TARGET_DIR)/usr/bin/$(7ZIP_P7A_FILE)
	$(INSTALL) -D -m 0755 $(7ZIP_P7R_TARGET)/_o/$(7ZIP_P7R_FILE) $(TARGET_DIR)/usr/bin/$(7ZIP_P7R_FILE)
endef

define HOST_7ZIP_BUILD_CMDS
	$(HOST_CONFIGURE_OPTS) $(MAKE) -C $(7ZIP_P7A_TARGET) -f makefile.gcc
	$(HOST_CONFIGURE_OPTS) $(MAKE) -C $(7ZIP_P7R_TARGET) -f makefile.gcc
endef

define HOST_7ZIP_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(7ZIP_P7A_TARGET)/_o/$(7ZIP_P7A_FILE) $(HOST_DIR)/bin/$(7ZIP_P7A_FILE)
	$(INSTALL) -D -m 0755 $(7ZIP_P7R_TARGET)/_o/$(7ZIP_P7R_FILE) $(HOST_DIR)/bin/$(7ZIP_P7R_FILE)
endef

$(eval $(generic-package))
$(eval $(host-generic-package))
