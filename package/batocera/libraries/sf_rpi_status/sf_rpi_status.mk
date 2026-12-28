################################################################################
#
# sf_rpi_status
#
################################################################################
# Version: Commits on Feb 06, 2026
SF_RPI_STATUS_VERSION = 1.1.8
SF_RPI_STATUS_SITE = $(call github,sunfounder,sf_rpi_status,$(SF_RPI_STATUS_VERSION))
SF_RPI_STATUS_LICENSE = GPL-2.0
SF_RPI_STATUS_LICENSE_FILES = LICENSE
SF_RPI_STATUS_DEPENDENCIES = python-psutil python-pyudev python-requests

SF_RPI_STATUS_SETUP_TYPE = setuptools

$(eval $(python-package))
