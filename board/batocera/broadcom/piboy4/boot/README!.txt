BATOCERA FOR THE EXPERIMENTAL PI DMG AND XRS CASES
==================================================

This image is set up for the Experimental Pi DMG case.

All the files named below are on the boot partition of the card, next to this one.

CHOOSING THE CASE
-----------------

The case is chosen in "batocera-boot.conf". Enable only one, then reboot:

    DMG case (default):   piboy.enabled=1   piboyxrs.enabled=0
    XRS case:             piboy.enabled=0   piboyxrs.enabled=1
    No case:              piboy.enabled=0   piboyxrs.enabled=0

Each setting goes on its own line. If both are set to 1, the DMG case is used.

The two cases share one driver, "xpi_gamecon". Batocera loads it with the right
option for the case. To see which one is in use, run this over SSH:

    dmesg | grep -i gamecon

RUNNING ON A STANDALONE RASPBERRY PI 4 OR 5 (no case)
-----------------------------------------------------

1. Copy "config_rpi.txt" over "config.txt".
2. In "batocera-boot.conf", set both "piboy.enabled=0" and "piboyxrs.enabled=0".

To go back to the DMG case, copy "config_piboy.txt" over "config.txt" and set "piboy.enabled=1".
If you have changed "config.txt" yourself, keep a copy of it under another name first.

GOING BACK TO THE FKMS DISPLAY DRIVER (DMG case, Raspberry Pi 4)
---------------------------------------------------------------

The DMG case uses the full KMS display driver. "config_fkms.txt" runs it with the older FKMS driver.

1. Copy "config_fkms.txt" over "config.txt". Leave "piboy.enabled=1".
2. To return to KMS, copy "config_piboy.txt" over "config.txt".

Have fun!
