################################################################################
#
# python-batocera-common
#
################################################################################

PYTHON_BATOCERA_COMMON_SETUP_TYPE = hatch
PYTHON_BATOCERA_COMMON_DEPENDENCIES += python-pyyaml python-ruamel-yaml python-typing-extensions sdl3

HOST_PYTHON_BATOCERA_COMMON_SETUP_TYPE = hatch
HOST_PYTHON_BATOCERA_COMMON_DEPENDENCIES += host-python-pyyaml host-python-ruamel-yaml
HOST_PYTHON_BATOCERA_COMMON_DEPENDENCIES += host-python-typing-extensions

$(eval $(local-python-package))
$(eval $(host-local-python-package))
