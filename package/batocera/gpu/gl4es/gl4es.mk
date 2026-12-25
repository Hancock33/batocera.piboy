################################################################################
#
# gl4es
#
################################################################################
# Version: Commits on Dec 19, 2026
GL4ES_VERSION = afa2a3466a91b6e84c284e95e7586107c4cbd869
GL4ES_SITE = $(call github,ptitSeb,gl4es,$(GL4ES_VERSION))
GL4ES_LICENSE = MIT
GL4ES_LICENSE_FILES = LICENSE

GL4ES_INSTALL_STAGING = YES

# Upstream installs to usr/lib/gl4es below the prefix
GL4ES_CONF_OPTS += -DCMAKE_INSTALL_PREFIX=/
GL4ES_CONF_OPTS += -DCMAKE_POLICY_VERSION_MINIMUM=3.5
GL4ES_CONF_OPTS += -DNO_INIT_CONSTRUCTOR=ON

ifeq ($(BR2_PACKAGE_XSERVER_XORG_SERVER),)
GL4ES_CONF_OPTS += -DNOX11=ON
else
GL4ES_DEPENDENCIES += xlib_libX11
endif

ifeq ($(BR2_PACKAGE_MESA3D),y)
GL4ES_DEPENDENCIES += mesa3d
endif

define GL4ES_FIX_SO
	cd $(STAGING_DIR)/usr/lib/gl4es && ln -sf libGL.so.1 libGL.so
endef

GL4ES_POST_INSTALL_STAGING_HOOKS += GL4ES_FIX_SO

$(eval $(cmake-package))
