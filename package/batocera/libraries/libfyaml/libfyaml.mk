################################################################################
#
# libfyaml
#
################################################################################
# Version: Commits on Nov 11, 2026
LIBFYAML_VERSION = v1.0.0-rc2
LIBFYAML_SITE = $(call github,pantoniou,libfyaml,$(LIBFYAML_VERSION))
LIBFYAML_LICENSE = MIT
LIBFYAML_LICENSE_FILES = LICENSE
LIBFYAML_DEPENDENCIES = host-pkgconf

LIBFYAML_INSTALL_STAGING = YES

LIBFYAML_CONF_OPTS += -DENABLE_PYTHON_BINDINGS=OFF
HOST_LIBFYAML_CONF_OPTS += -DENABLE_PYTHON_BINDINGS=OFF

$(eval $(cmake-package))
$(eval $(host-cmake-package))
