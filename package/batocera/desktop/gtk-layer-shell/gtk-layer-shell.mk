################################################################################
#
# gtk-layer-shell
#
################################################################################
# Version: Commits on Apr 04, 2026
GTK_LAYER_SHELL_VERSION = v0.10.1
GTK_LAYER_SHELL_SITE = $(call github,wmww,gtk-layer-shell,$(GTK_LAYER_SHELL_VERSION))
GTK_LAYER_SHELL_LICENSE = LGPL-3.0
GTK_LAYER_SHELL_LICENSE_FILES = LICENSE_LGPL.txt
GTK_LAYER_SHELL_DEPENDENCIES = libglib2 libgtk3 wayland

GTK_LAYER_SHELL_INSTALL_STAGING = YES

GTK_LAYER_SHELL_CONF_OPTS += -Ddocs=false
GTK_LAYER_SHELL_CONF_OPTS += -Dexamples=false
GTK_LAYER_SHELL_CONF_OPTS += -Dintrospection=true
GTK_LAYER_SHELL_CONF_OPTS += -Dtests=false
GTK_LAYER_SHELL_CONF_OPTS += -Dvapi=false

$(eval $(meson-package))
