################################################################################
#
# batocera-system
#
################################################################################
# Version: Commits on Oct 29, 2026
BATOCERA_SYSTEM_ID_VERSION = $(shell date "+%y.%m")

BATOCERA_SYSTEM_RELEASE_TYPE = -dev
BATOCERA_SYSTEM_VERSION = $(BATOCERA_SYSTEM_ID_VERSION)$(BATOCERA_SYSTEM_RELEASE_TYPE)
BATOCERA_SYSTEM_SOURCE =
BATOCERA_SYSTEM_LICENSE = LGPL-3.0+
BATOCERA_SYSTEM_DATE_TIME = $(shell date "+%d/%m/%Y %H:%M")
BATOCERA_SYSTEM_DATE = $(shell date "+%d/%m/%y")
BATOCERA_SYSTEM_DEPENDENCIES = tzdata
BATOCERA_SYSTEM_INSTALL_IMAGES = YES

ifneq (,$(findstring dev,$(BATOCERA_SYSTEM_RELEASE_TYPE)))
BATOCERA_SYSTEM_BUILD_ID = "-$(shell cd $(BR2_EXTERNAL_BATOCERA_PATH) && git rev-parse --short HEAD)"
else
BATOCERA_SYSTEM_BUILD_ID =
endif
define BATOCERA_SYSTEM_INSTALL_TARGET_CMDS
	# version/arch
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera
	echo -n "$(BATOCERA_ARCH)" > $(TARGET_DIR)/usr/share/batocera/batocera.arch
	echo $(BATOCERA_SYSTEM_VERSION)$(BATOCERA_SYSTEM_BUILD_ID) $(BATOCERA_SYSTEM_DATE_TIME) > $(TARGET_DIR)/usr/share/batocera/batocera.version

	# datainit
	$(INSTALL) -D -m 0644 $(BATOCERA_SYSTEM_PKGDIR)/batocera.conf $(TARGET_DIR)/usr/share/batocera/datainit/system/batocera.conf
	# sysconfigs (default batocera.conf for boards)
	$(INSTALL) -d $(TARGET_DIR)/usr/share/batocera/sysconfigs
	if test -d $(BATOCERA_SYSTEM_PKGDIR)/sysconfigs/$(BATOCERA_ARCH); then \
		cp -pr $(BATOCERA_SYSTEM_PKGDIR)/sysconfigs/$(BATOCERA_ARCH)/* \
			$(TARGET_DIR)/usr/share/batocera/sysconfigs; \
	fi

	# mounts
	$(INSTALL) -d $(TARGET_DIR)/boot $(TARGET_DIR)/overlay $(TARGET_DIR)/userdata

	# variables
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/etc/profile.d $(BATOCERA_SYSTEM_PKGDIR)/xdg.sh $(BATOCERA_SYSTEM_PKGDIR)/dbus.sh
	# list of modules that don't like suspend
	$(INSTALL) -d $(TARGET_DIR)/etc/pm/config.d
	echo 'SUSPEND_MODULES="rtw88_8822ce"' > $(TARGET_DIR)/etc/pm/config.d/config
endef

ifeq ($(BR2_PACKAGE_WAYLAND),y)
define BATOCERA_SYSTEM_INSTALL_WAYLAND
	$(INSTALL) -D -m 0644 $(BATOCERA_SYSTEM_PKGDIR)/wayland.sh $(TARGET_DIR)/etc/profile.d/wayland.sh
endef
BATOCERA_SYSTEM_POST_INSTALL_TARGET_HOOKS += BATOCERA_SYSTEM_INSTALL_WAYLAND
endif

define BATOCERA_SYSTEM_INSTALL_IMAGES_CMDS
	# batocera-boot.conf
	$(INSTALL) -D -m 0644 $(BATOCERA_SYSTEM_PKGDIR)/batocera-boot.conf $(BINARIES_DIR)/batocera-boot.conf
endef

ifeq ($(BR2_PACKAGE_XPI_GAMECON_RPI),y)
define BATOCERA_SYSTEM_PYBOY_INSTALL
	$(INSTALL) -D -m 0644 $(BATOCERA_SYSTEM_PKGDIR)/batocera-boot.piboy $(BINARIES_DIR)/batocera-boot.conf
endef
BATOCERA_SYSTEM_POST_INSTALL_IMAGES_HOOKS += BATOCERA_SYSTEM_PYBOY_INSTALL

# performance governor by default, on charge and on battery
define BATOCERA_SYSTEM_PIBOY_POWER_MODE
	printf '\n## Power mode on charge and on battery\n%s\n%s\n' global.powermode=highperformance global.batterymode=highperformance \
		>> $(TARGET_DIR)/usr/share/batocera/datainit/system/batocera.conf
endef
BATOCERA_SYSTEM_POST_INSTALL_TARGET_HOOKS += BATOCERA_SYSTEM_PIBOY_POWER_MODE
endif
$(eval $(generic-package))
