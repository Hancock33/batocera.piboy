################################################################################
#
# gopher64
#
################################################################################
# Version: Commits on Dec 24, 2026
GOPHER64_VERSION = v1.2.8
GOPHER64_SITE = https://github.com/gopher64/gopher64
GOPHER64_SITE_METHOD = git
GOPHER64_GIT_SUBMODULES = YES
GOPHER64_LICENSE = GPL-3.0
GOPHER64_LICENSE_FILES = LICENSE
GOPHER64_DEPENDENCIES += sdl3 sdl3_ttf
GOPHER64_DEPENDENCIES += host-clang host-mold host-pkgconf
GOPHER64_EMULATOR_INFO = gopher64.emulator.yml

GOPHER64_CARGO_TARGET = $(subst -,_,$(RUSTC_TARGET_NAME))
GOPHER64_CARGO_ENV += GIT_DESCRIBE="$(GOPHER64_VERSION)"
# mold cannot link clang's LTO bitcode through the gcc driver, so the C/C++
# flags below turn off the -flto=thin set by build.rs
GOPHER64_CARGO_ENV += CC_$(GOPHER64_CARGO_TARGET)="$(HOST_DIR)/bin/clang"
GOPHER64_CARGO_ENV += CFLAGS_$(GOPHER64_CARGO_TARGET)="--target=$(GNU_TARGET_NAME) --sysroot=$(STAGING_DIR) --gcc-toolchain=$(HOST_DIR) -fno-lto"
GOPHER64_CARGO_ENV += CXX_$(GOPHER64_CARGO_TARGET)="$(HOST_DIR)/bin/clang++"
GOPHER64_CARGO_ENV += CXXFLAGS_$(GOPHER64_CARGO_TARGET)="--target=$(GNU_TARGET_NAME) --sysroot=$(STAGING_DIR) --gcc-toolchain=$(HOST_DIR) -fno-lto"
GOPHER64_CARGO_ENV += AR_$(GOPHER64_CARGO_TARGET)="$(HOST_DIR)/bin/llvm-ar"
GOPHER64_CARGO_ENV += LIBCLANG_PATH="$(HOST_DIR)/lib"
GOPHER64_CARGO_ENV += BINDGEN_EXTRA_CLANG_ARGS_$(GOPHER64_CARGO_TARGET)="--target=$(GNU_TARGET_NAME) --sysroot=$(STAGING_DIR) --gcc-toolchain=$(HOST_DIR) -resource-dir=$(HOST_DIR)/lib/clang/$(CLANG_VERSION_MAJOR)"
GOPHER64_CARGO_ENV += CARGO_TARGET_$(call UPPERCASE,$(RUSTC_TARGET_NAME))_RUSTFLAGS="-C link-arg=-fuse-ld=mold"

$(eval $(cargo-package))
$(eval $(emulator-info-package))
