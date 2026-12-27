################################################################################
#
# tvtextviewer
#
################################################################################
# Version: Commits on Jun 28, 2026
TVTEXTVIEWER_VERSION = 2e961201e2d5fa73be8b5f82977038f3fd22dbba
TVTEXTVIEWER_SITE = $(call github,lethal-guitar,TvTextViewer,$(TVTEXTVIEWER_VERSION))
TVTEXTVIEWER_LICENSE = MIT
TVTEXTVIEWER_LICENSE_FILES = LICENSE
TVTEXTVIEWER_DEPENDENCIES = libgles sdl2
TVTEXTVIEWER_DEPENDENCIES += host-pkgconf

# Fetch the submodules separately, there is no need to clone the git repo
# Update these commits to match the submodules on version bumps
TVTEXTVIEWER_CXXOPTS_VERSION = 302302b30839505703d37fb82f536c53cf9172fa
TVTEXTVIEWER_CXXOPTS_SOURCE = cxxopts-$(TVTEXTVIEWER_CXXOPTS_VERSION).tar.gz
TVTEXTVIEWER_EXTRA_DOWNLOADS += $(call github,jarro2783,cxxopts,$(TVTEXTVIEWER_CXXOPTS_VERSION))/$(TVTEXTVIEWER_CXXOPTS_SOURCE)
TVTEXTVIEWER_IMGUI_VERSION = 626e3e2b3bc1d3802ef177b497b00c5da98e93ee
TVTEXTVIEWER_IMGUI_SOURCE = imgui-$(TVTEXTVIEWER_IMGUI_VERSION).tar.gz
TVTEXTVIEWER_EXTRA_DOWNLOADS += $(call github,ocornut,imgui,$(TVTEXTVIEWER_IMGUI_VERSION))/$(TVTEXTVIEWER_IMGUI_SOURCE)

define TVTEXTVIEWER_EXTRACT_SUBMODULES
	$(INSTALL) -d $(@D)/3rd_party/cxxopts
	$(TAR) -xzf $(TVTEXTVIEWER_DL_DIR)/$(TVTEXTVIEWER_CXXOPTS_SOURCE) -C $(@D)/3rd_party/cxxopts --strip-components=1
	$(INSTALL) -d $(@D)/3rd_party/imgui
	$(TAR) -xzf $(TVTEXTVIEWER_DL_DIR)/$(TVTEXTVIEWER_IMGUI_SOURCE) -C $(@D)/3rd_party/imgui --strip-components=1
endef
TVTEXTVIEWER_POST_EXTRACT_HOOKS += TVTEXTVIEWER_EXTRACT_SUBMODULES

define TVTEXTVIEWER_BUILD_CMDS
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C $(@D)/ -f Makefile
endef

define TVTEXTVIEWER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/text_viewer $(TARGET_DIR)/usr/bin/text_viewer
endef

$(eval $(generic-package))
