################################################################################
#
# rapidyaml
#
################################################################################
# Version: Commits on Jul 22, 2026
RAPIDYAML_VERSION = v0.16.0
RAPIDYAML_SOURCE = rapidyaml.$(RAPIDYAML_VERSION).src.tgz
RAPIDYAML_SITE = https://github.com/biojppm/rapidyaml/releases/download/$(RAPIDYAML_VERSION)
RAPIDYAML_LICENSE = MIT
RAPIDYAML_LICENSE_FILES = LICENSE.txt

RAPIDYAML_SUPPORTS_IN_SOURCE_BUILD = NO
RAPIDYAML_INSTALL_STAGING = YES

$(eval $(cmake-package))
