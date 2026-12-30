################################################################################
#
# libretro-kronos
#
################################################################################
# Version: Commits on Aug 07, 2026
LIBRETRO_KRONOS_VERSION = e21fe2f983165eb80800d1916d59234680ebaa45
LIBRETRO_KRONOS_SITE = $(call github,FCare,kronos,$(LIBRETRO_KRONOS_VERSION))
LIBRETRO_KRONOS_LICENSE = BSD-3-Clause
LIBRETRO_KRONOS_EMULATOR_INFO = kronos.libretro.core.yml

ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
LIBRETRO_KRONOS_DEPENDENCIES += libgl
else
LIBRETRO_KRONOS_DEPENDENCIES += libgles
endif

ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_XU4),y)
LIBRETRO_KRONOS_PLATFORM = odroid
LIBRETRO_KRONOS_EXTRA_ARGS += BOARD=ODROID-XU4 FORCE_GLES=1
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_S922X),y)
LIBRETRO_KRONOS_PLATFORM = odroid-n2
LIBRETRO_KRONOS_EXTRA_ARGS += FORCE_GLES=1
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3399),y)
LIBRETRO_KRONOS_PLATFORM = rockpro64
LIBRETRO_KRONOS_EXTRA_ARGS += FORCE_GLES=1
else ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_S905GEN3),y)
LIBRETRO_KRONOS_PLATFORM = odroid-c4
LIBRETRO_KRONOS_EXTRA_ARGS += FORCE_GLES=1
else
LIBRETRO_KRONOS_PLATFORM = $(RETROARCH_LIBRETRO_PLATFORM)
endif

# sh2_functions.inc defines a function for each of the 65536 SH-2 opcodes, which
# takes very long to compile as a single file. Split it by the top 4 bits of the
# opcode, and only keep the prototypes and the table in the original file.
LIBRETRO_KRONOS_SH2_DIR = $(@D)/yabause/src/core/sh2/sh2_kronos

define LIBRETRO_KRONOS_SPLIT_SH2_OPCODES
	awk -v src="$(LIBRETRO_KRONOS_SH2_DIR)/src/sh2_opcodes" ' \
		BEGIN { \
			for (i = 0; i < 16; i++) \
				print "#define SH2_OPCODES_PART\n#include \"sh2_opcodes.c\"" > (src "_" i ".c"); \
		}; \
		/^opcode_func / { table = 1 }; \
		table { print; next }; \
		/^#(ifndef|define) init_/ { split($$2, op, "_"); part = src "_" op[2] ".c" }; \
		/^void FASTCALL call_/ { print $$0 ";" }; \
		part { print > part }' \
		$(LIBRETRO_KRONOS_SH2_DIR)/include/sh2_functions.inc \
		> $(LIBRETRO_KRONOS_SH2_DIR)/include/sh2_functions.inc.new
	mv $(LIBRETRO_KRONOS_SH2_DIR)/include/sh2_functions.inc.new \
		$(LIBRETRO_KRONOS_SH2_DIR)/include/sh2_functions.inc
endef
LIBRETRO_KRONOS_POST_PATCH_HOOKS += LIBRETRO_KRONOS_SPLIT_SH2_OPCODES

define LIBRETRO_KRONOS_BUILD_CMDS
	$(SED) "s|\-O[23]|$(TARGET_OPTIMIZATION)|g" $(@D)/yabause/src/libretro/Makefile
	$(MAKE) -C $(@D)/yabause/src/libretro -f Makefile generate-files && \
	$(TARGET_CONFIGURE_OPTS) $(MAKE) CXX="$(TARGET_CXX)" CC="$(TARGET_CC)" -C \
		$(@D)/yabause/src/libretro -f Makefile \
		platform="$(LIBRETRO_KRONOS_PLATFORM)" $(LIBRETRO_KRONOS_EXTRA_ARGS)
endef

define LIBRETRO_KRONOS_INSTALL_TARGET_CMDS
	$(INSTALL) -D $(@D)/yabause/src/libretro/kronos_libretro.so $(TARGET_DIR)/usr/lib/libretro/kronos_libretro.so
endef

$(eval $(generic-package))
$(eval $(emulator-info-package))
