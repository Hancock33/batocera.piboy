################################################################################
#
# swh-plugins
#
################################################################################
# Version: Commits on May 24, 2024
SWH_PLUGINS_VERSION = 0f54d2430febb4d5f02d13132dd91d7345e080b5
SWH_PLUGINS_SITE = $(call github,swh,ladspa,$(SWH_PLUGINS_VERSION))
SWH_PLUGINS_LICENSE = GPL-2.0+
SWH_PLUGINS_LICENSE_FILES = COPYING
SWH_PLUGINS_DEPENDENCIES = host-libxml-parser-perl

# only the dynamics plugins, built without the autotools/gettext tree
SWH_PLUGINS_LADSPA = sc4_1882 fast_lookahead_limiter_1913

define SWH_PLUGINS_BUILD_CMDS
	touch $(@D)/config.h
	$(foreach p,$(SWH_PLUGINS_LADSPA), \
		cd $(@D) && $(PERL) ./makestub.pl $(p).xml > $(p).c$(sep))
	cd $(@D) && $(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -fPIC -shared -I. \
		sc4_1882.c util/db.c util/rms.c -lm -o sc4_1882.so
	cd $(@D) && $(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -fPIC -shared -I. \
		fast_lookahead_limiter_1913.c -lm -o fast_lookahead_limiter_1913.so
endef

define SWH_PLUGINS_INSTALL_TARGET_CMDS
	$(foreach p,$(SWH_PLUGINS_LADSPA), \
		$(INSTALL) -D -m 0755 $(@D)/$(p).so $(TARGET_DIR)/usr/lib/ladspa/$(p).so$(sep))
endef

$(eval $(generic-package))
