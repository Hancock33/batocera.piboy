################################################################################
#
# sdl2-touch-test
#
################################################################################
# Version: Commits on Oct 17, 2026
SDL2_TOUCH_TEST_VERSION = 1.4
SDL2_TOUCH_TEST_SOURCE =
SDL2_TOUCH_TEST_LICENSE = LGPL-3.0+
SDL2_TOUCH_TEST_DEPENDENCIES = sdl2 sdl2_ttf udev

define SDL2_TOUCH_TEST_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-o $(@D)/sdl2-touch-test $(SDL2_TOUCH_TEST_PKGDIR)/sdl2-touch-test.c \
		-lSDL2 -lSDL2_ttf -ludev -lm
endef

define SDL2_TOUCH_TEST_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sdl2-touch-test $(TARGET_DIR)/usr/bin/sdl2-touch-test
endef

$(eval $(generic-package))
