################################################################################
#
# gamenetworkingsockets
#
################################################################################
# Version: Commits on Dec 05, 2026
GAMENETWORKINGSOCKETS_VERSION = 27706bd740db333167f4c6b7f7bf7723479f8aaa
GAMENETWORKINGSOCKETS_SITE = https://github.com/ValveSoftware/GameNetworkingSockets
GAMENETWORKINGSOCKETS_SITE_METHOD = git
GAMENETWORKINGSOCKETS_GIT_SUBMODULES = YES
GAMENETWORKINGSOCKETS_LICENSE = BSD-3-Clause
GAMENETWORKINGSOCKETS_LICENSE_FILES = LICENSE
GAMENETWORKINGSOCKETS_DEPENDENCIES = openssl protobuf

GAMENETWORKINGSOCKETS_SUPPORTS_IN_SOURCE_BUILD = NO
GAMENETWORKINGSOCKETS_INSTALL_STAGING = YES

$(eval $(cmake-package))
