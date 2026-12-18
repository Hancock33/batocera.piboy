################################################################################
#
# python-pyxel
#
################################################################################
# Version: Commits on Dec 16, 2026
PYTHON_PYXEL_VERSION = v3.0.8
PYTHON_PYXEL_SITE = $(call github,kitao,pyxel,$(PYTHON_PYXEL_VERSION))
PYTHON_PYXEL_LICENSE = MIT
PYTHON_PYXEL_DEPENDENCIES = evmapy sdl2
PYTHON_PYXEL_DEPENDENCIES += host-rust-bin
PYTHON_PYXEL_EMULATOR_INFO = pyxel.emulator.yml

PYTHON_PYXEL_SETUP_TYPE = maturin
PYTHON_PYXEL_CARGO_MANIFEST_PATH = crates/pyxel-core/Cargo.toml

PYTHON_PYXEL_SUBDIR = python

PYTHON_PYXEL_ENV += BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$(STAGING_DIR) -I$(STAGING_DIR)/usr/include -I$(STAGING_DIR)/usr/include/SDL2" LIBRARY_PATH="$(STAGING_DIR)/usr/lib"

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_X86_64_ANY),y)
PYTHON_PYXEL_CARGO_TARGET = x86_64-unknown-linux-gnu
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3288),y)
PYTHON_PYXEL_CARGO_TARGET = aarch64-unknown-linux-gnu
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3399),y)
PYTHON_PYXEL_CARGO_TARGET = aarch64-unknown-linux-gnu
endif

PYTHON_PYXEL_ENV += CARGO_HOME=$(@D) TARGET=$(PYTHON_PYXEL_CARGO_TARGET)

# upstream's own `make build` stages these into the package dir before running maturin
define PYTHON_PYXEL_STAGE_PACKAGE_FILES
	cp -f $(@D)/LICENSE $(@D)/README.md $(@D)/python/pyxel/
endef

define PYTHON_PYXEL_REMOVE_PREVIOUS
	rm -rf $(TARGET_DIR)/usr/bin/pyxel
endef

define PYTHON_PYXEL_SAMPLE_AND_KEYS
	cp -rf $(@D)/python/pyxel $(TARGET_DIR)/usr/lib/python*/site-packages/
	rm -rf $(TARGET_DIR)/usr/lib/python*/site-packages/pyxel/examples
	cd $(TARGET_DIR)/usr/lib/python*/site-packages/pyxel && ln -sf ../pyxel_extension .
	$(INSTALL) -D -m 0644 $(PYTHON_PYXEL_PKGDIR)/pyxel.keys $(TARGET_DIR)/usr/share/evmapy/pyxel.keys
endef

PYTHON_PYXEL_PRE_BUILD_HOOKS += PYTHON_PYXEL_STAGE_PACKAGE_FILES
PYTHON_PYXEL_PRE_INSTALL_TARGET_HOOKS += PYTHON_PYXEL_REMOVE_PREVIOUS
PYTHON_PYXEL_POST_INSTALL_TARGET_HOOKS += PYTHON_PYXEL_SAMPLE_AND_KEYS

$(eval $(python-package))
# python-package sets this to run cargo after download, but we want to let maturin do that
PYTHON_PYXEL_DOWNLOAD_POST_PROCESS =
$(eval $(emulator-info-package))
