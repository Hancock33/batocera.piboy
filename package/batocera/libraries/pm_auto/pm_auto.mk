################################################################################
#
# pm_auto
#
################################################################################
# Version: Commits on Jun 23, 2026
PM_AUTO_VERSION = v2.0.5
PM_AUTO_SITE = $(call github,sunfounder,pm_auto,$(PM_AUTO_VERSION))
PM_AUTO_LICENSE = GPL-2.0
PM_AUTO_LICENSE_FILES = LICENSE
PM_AUTO_DEPENDENCIES += python-adafruit-circuitpython-neopixel-spi
PM_AUTO_DEPENDENCIES += python-adafruit-circuitpython-requests python-evdev python-gpiod python-gpiozero
PM_AUTO_DEPENDENCIES += python-lgpio python-numpy python-pillow python-psutil python-smbus2
PM_AUTO_DEPENDENCIES += sf_rpi_status

PM_AUTO_SETUP_TYPE = setuptools

$(eval $(python-package))
