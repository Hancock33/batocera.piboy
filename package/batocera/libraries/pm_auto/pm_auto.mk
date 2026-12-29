################################################################################
#
# pm_auto
#
################################################################################
# Version: Commits on Dec 28, 2026
PM_AUTO_VERSION = 2.0.10
PM_AUTO_SITE = $(call github,sunfounder,pm_auto,$(PM_AUTO_VERSION))
PM_AUTO_LICENSE = GPL-2.0
PM_AUTO_LICENSE_FILES = LICENSE
PM_AUTO_DEPENDENCIES += python-adafruit-circuitpython-neopixel-spi python-evdev python-gpiod
PM_AUTO_DEPENDENCIES += python-gpiozero python-lgpio python-numpy python-pillow python-psutil
PM_AUTO_DEPENDENCIES += python-smbus2 sf_rpi_status

PM_AUTO_SETUP_TYPE = setuptools

$(eval $(python-package))
