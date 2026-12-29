################################################################################
#
# xemu
#
################################################################################
# Version: Commits on Nov 26, 2026
XEMU_VERSION = v0.8.141
XEMU_SITE = https://github.com/xemu-project/xemu.git
XEMU_SITE_METHOD = git
# No GIT_SUBMODULES: they are only firmware sources (2.4GB) and CI scripts
XEMU_LICENSE = GPL-2.0
XEMU_DEPENDENCIES = dsp56300 glslang json-for-modern-cpp libcurl libepoxy libglib2 libgtk3
XEMU_DEPENDENCIES += libpcap libsamplerate libusb pixman sdl3 slirp vulkan-headers
XEMU_DEPENDENCIES += vulkan-loader xxhash zlib
XEMU_DEPENDENCIES += host-cmake host-meson host-pkgconf host-python-distlib host-python-pyyaml
XEMU_DEPENDENCIES += host-python3
XEMU_EMULATOR_INFO = xemu.emulator.yml

XEMU_EXTRA_DOWNLOADS = https://github.com/xemu-project/xemu-dashboard/releases/download/v20250806-0635/xbox_hdd.qcow2

XEMU_CONF_OPTS += --disable-werror
XEMU_CONF_OPTS += --enable-lto
XEMU_CONF_OPTS += --enable-pixman
XEMU_CONF_OPTS += --extra-cflags="-DXBOX=1 -Wno-error=redundant-decls $(TARGET_CFLAGS)"
XEMU_CONF_OPTS += --target-list=i386-softmmu

ifeq ($(BR2_x86_x86_64_v3),y)
XEMU_CONF_OPTS += --x86-version=3
endif

# meson needs cmake for the bundled glslang subproject
# give it buildroot's cmake toolchain so lookups stay in staging, not host
define XEMU_CONFIGURE_CMDS
	printf "[properties]\ncmake_toolchain_file = '%s'\ncmake_defaults = false\n" $(HOST_DIR)/share/buildroot/toolchainfile.cmake > $(@D)/configs/meson/linux.txt
	cd $(@D) && $(TARGET_CONFIGURE_OPTS) SSL_CERT_DIR=/etc/ssl/certs CMAKE=$(BR2_CMAKE) ./configure $(XEMU_CONF_OPTS)
endef

define XEMU_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)
endef

define XEMU_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/qemu-system-i386 $(TARGET_DIR)/usr/bin/xemu
	$(INSTALL) -d $(TARGET_DIR)/usr/share/xemu/data
	cp $(@D)/data/* $(TARGET_DIR)/usr/share/xemu/data/
	cp $(XEMU_DL_DIR)/xbox_hdd.qcow2 $(TARGET_DIR)/usr/share/xemu/data/
endef

define XEMU_VERSION_DETAILS
	git -C $(XEMU_DL_DIR)/git rev-parse HEAD 2>/dev/null | tr -d '\n' > $(@D)/XEMU_COMMIT
	git -C $(XEMU_DL_DIR)/git symbolic-ref --short HEAD | cut -d'/' -f2- > $(@D)/XEMU_BRANCH
	git -C $(XEMU_DL_DIR)/git describe --tags --match 'v*' | cut -c 2- | tr -d '\n' > $(@D)/XEMU_VERSION
endef

# Meson subprojects, fetched at the revisions pinned in subprojects/*.wrap
XEMU_SUBPROJECTS = SPIRV-Reflect VulkanMemoryAllocator berkeley-softfloat-3 berkeley-testfloat-3
XEMU_SUBPROJECTS += genconfig glslang imgui implot keycodemapdb nv2a_vsh_cpu tomlplusplus volk xxhash

define XEMU_GET_SUBPROJECTS
	$(BR2_EXTERNAL_BATOCERA_PATH)/scripts/dev/fetch_meson_subprojects.sh $(@D) $(XEMU_DL_DIR)/subprojects $(XEMU_SUBPROJECTS)
endef

XEMU_PRE_PATCH_HOOKS += XEMU_VERSION_DETAILS XEMU_GET_SUBPROJECTS

$(eval $(autotools-package))
$(eval $(emulator-info-package))
