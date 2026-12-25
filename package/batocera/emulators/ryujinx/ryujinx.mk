################################################################################
#
# ryujinx
#
################################################################################
# Version: Commits on Dec 20, 2026
RYUJINX_VERSION = cbcab92d3132a4cce02ccca80552b4374c7e0fbf
RYUJINX_SITE = https://git.ryujinx.app/projects/Kenji-NX.git
RYUJINX_SITE_METHOD = git
RYUJINX_GIT_SUBMODULES = YES
RYUJINX_LICENSE = MIT
RYUJINX_DEPENDENCIES = adwaita-icon-theme alsa-lib fontconfig hicolor-icon-theme jack2
RYUJINX_DEPENDENCIES += librsvg openal pulseaudio sdl3
RYUJINX_EMULATOR_INFO = ryujinx.emulator.yml

RYUJINX_DOTNET_VERSION = 11.0.101

ifeq ($(BR2_x86_64),y)
RYUJINX_DOTNET_FILE = dotnet-sdk-$(RYUJINX_DOTNET_VERSION)-linux-x64.tar.gz
RYUJINX_EXTRA_DOWNLOADS = https://builds.dotnet.microsoft.com/dotnet/Sdk/$(RYUJINX_DOTNET_VERSION)/$(RYUJINX_DOTNET_FILE)
else
RYUJINX_DOTNET_FILE = dotnet-sdk-$(RYUJINX_DOTNET_VERSION)-linux-arm64.tar.gz
RYUJINX_EXTRA_DOWNLOADS = https://builds.dotnet.microsoft.com/dotnet/Sdk/$(RYUJINX_DOTNET_VERSION)/$(RYUJINX_DOTNET_FILE)
endif

# Keep the NuGet caches in the build folder, away from the build user's own
RYUJINX_DOTNET_ENV = PATH=$(HOST_DIR)/dotnet:$(PATH)
RYUJINX_DOTNET_ENV += DOTNET_CLI_TELEMETRY_OPTOUT=1
RYUJINX_DOTNET_ENV += NUGET_HTTP_CACHE_PATH=$(@D)/.nuget/http-cache
RYUJINX_DOTNET_ENV += NUGET_PACKAGES=$(@D)/.nuget/packages
RYUJINX_DOTNET_ENV += NUGET_PLUGINS_CACHE_PATH=$(@D)/.nuget/plugins-cache
RYUJINX_DOTNET_ENV += NUGET_SCRATCH=$(@D)/.nuget/scratch

define RYUJINX_BUILD_CMDS
	cd $(@D) && $(RYUJINX_DOTNET_ENV) $(HOST_DIR)/dotnet/dotnet publish -c Release -r linux-x64 --nologo --self-contained true -p:DebugType=none -p:ExtraDefineConstants=DISABLE_UPDATER -o ./publish src/Ryujinx
endef

define RYUJINX_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/bin/ryujinx
	$(INSTALL) -d $(TARGET_DIR)/usr/bin/ryujinx
	cp -a $(@D)/publish/* $(TARGET_DIR)/usr/bin/ryujinx
	rm -rf   $(TARGET_DIR)/usr/bin/ryujinx/{libSDL3.so,libav*,libglfw*}
	$(INSTALL) -D -m 0644 -t $(TARGET_DIR)/usr/share/mime $(@D)/publish/mime/Ryujinx.xml
endef

define RYUJINX_DOTNET_INSTALL
	rm -rf $(HOST_DIR)/dotnet
	mkdir $(HOST_DIR)/dotnet
	$(TAR) -xf $(RYUJINX_DL_DIR)/$(RYUJINX_DOTNET_FILE) -C $(HOST_DIR)/dotnet
endef

RYUJINX_POST_EXTRACT_HOOKS += RYUJINX_DOTNET_INSTALL

$(eval $(generic-package))
$(eval $(emulator-info-package))
