# RetroFlag SUPERPi Case LED Fix

A GPIO14 LED startup fix for Batocera v44.

## Developer
Heloisa Lima

## Compatibility
- Raspberry Pi 3
- RetroFlag SUPERPi Case
- Batocera v44

## Features
- Restores the front LED after boot
- Preserves native RETROFLAG support
- Automatically checks GPIO14 during startup
- Does not modify Power or Reset GPIOs

## Installation

Copy the script to /userdata/system and run:

```bash
bash /userdata/system/fix_superpi_led_boot.sh
reboot
```

## Status
LED fix tested successfully on Raspberry Pi 3
with RetroFlag SUPERPi Case and Batocera v44.
