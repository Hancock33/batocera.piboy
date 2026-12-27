################################################################################
#
# nukem2
#
################################################################################
# Version: Commits on Sept 28, 2026
NUKEM2_VERSION = 30afeff8f0b105eac77ee0a2fbd54b06e1a49b60
NUKEM2_SITE = $(call github,lethal-guitar,RigelEngine,$(NUKEM2_VERSION))
NUKEM2_LICENSE = GPL-2.0
NUKEM2_DEPENDENCIES = glm sdl2 sdl2_mixer
NUKEM2_EMULATOR_INFO = nukem2.emulator.yml

NUKEM2_SUPPORTS_IN_SOURCE_BUILD = NO

NUKEM2_CONF_OPTS += -DUSE_GL_ES=ON
NUKEM2_CONF_OPTS += -DWARNINGS_AS_ERRORS=OFF

# Fetch the submodules separately, there is no need to clone the git repo
# Update these commits to match the submodules on version bumps
NUKEM2_ENTITYX_VERSION = 87ca0003248bdf5a5b8e8e8f957e0ff3efbf5aae
NUKEM2_ENTITYX_SOURCE = entityx-$(NUKEM2_ENTITYX_VERSION).tar.gz
NUKEM2_EXTRA_DOWNLOADS += $(call github,alecthomas,entityx,$(NUKEM2_ENTITYX_VERSION))/$(NUKEM2_ENTITYX_SOURCE)
NUKEM2_IMGUI_VERSION = eda7792b151d138e15df951578253b821ceed5a3
NUKEM2_IMGUI_SOURCE = imgui-$(NUKEM2_IMGUI_VERSION).tar.gz
NUKEM2_EXTRA_DOWNLOADS += $(call github,ocornut,imgui,$(NUKEM2_IMGUI_VERSION))/$(NUKEM2_IMGUI_SOURCE)

define NUKEM2_EXTRACT_SUBMODULES
	$(INSTALL) -d $(@D)/3rd_party/entityx
	$(TAR) -xzf $(NUKEM2_DL_DIR)/$(NUKEM2_ENTITYX_SOURCE) -C $(@D)/3rd_party/entityx --strip-components=1
	$(INSTALL) -d $(@D)/3rd_party/imgui/imgui
	$(TAR) -xzf $(NUKEM2_DL_DIR)/$(NUKEM2_IMGUI_SOURCE) -C $(@D)/3rd_party/imgui/imgui --strip-components=1
endef
NUKEM2_POST_EXTRACT_HOOKS += NUKEM2_EXTRACT_SUBMODULES

define NUKEM2_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/buildroot-build/src/RigelEngine $(TARGET_DIR)/usr/bin/RigelEngine
endef

$(eval $(cmake-package))
$(eval $(emulator-info-package))
