# 🎮 RetroFlag SUPERPi LED Fix

**Bring the front LED back to life after Batocera finishes booting.**

![Batocera](https://img.shields.io/badge/Batocera-v44-2563eb?style=for-the-badge)
![Raspberry Pi](https://img.shields.io/badge/Raspberry_Pi-3-c51a4a?style=for-the-badge&logo=raspberrypi&logoColor=white)
![Shell](https://img.shields.io/badge/Shell-Bash-16a34a?style=for-the-badge&logo=gnubash&logoColor=white)
![Status](https://img.shields.io/badge/LED-Fix_confirmed-059669?style=for-the-badge)

**Developer:** Heloisa Lima

> [!NOTE]
> The developer was notified, and It will already be fixed in **Batocera v45**.

> [!NOTE]
> Developed for the RetroFlag SUPERPi Case running Batocera v44 on Raspberry Pi 3. The LED fix was confirmed on this hardware by the developer.

---

## 📖 Table of Contents

- 🔴 [The problem](#the-problem)
- 🟢 [How it works](#how-it-works)
- 🧰 [Requirements](#requirements)
- 🚀 [Installation](#installation)
- 🔍 [Verification and troubleshooting](#verification-and-troubleshooting)
- ♻️ [Disable the fix](#disable-the-fix)
- 👩‍💻 [Developer](#developer)

## The problem

On the tested configuration, the SUPERPi front LED turned off after Batocera finished loading, even though the native RetroFlag service was active.

Inspecting GPIO 14 revealed the following state:

```text
14: ip -- | lo // GPIO14 = input
```

The LED control pin was configured as an input at a low logic level instead of an output driving a high logic level.

## How it works

The fix checks GPIO 14 and, if it is free and configured as an input, runs:

```bash
pinctrl set 14 op dh
```

| Argument | Meaning |
| :--- | :--- |
| `14` | GPIO 14 — front LED control |
| `op` | Configure the pin as an output |
| `dh` | Drive the output high (logic 1) |

**Expected result:**

```text
14: op dh | hi // GPIO14 = output
```

The installer creates the `SUPERPI_LED` Batocera service, which checks the pin immediately and every 15 seconds during the first 60 seconds of startup.

### Startup flow

| Stage | Action |
| :--- | :--- |
| 🔵 **Start** | Batocera launches the `SUPERPI_LED` service. |
| 🟡 **Check** | Inspect GPIO 14 and check whether another driver is using it. |
| 🟢 **Restore** | If the pin is free and configured as an input, set it to output HIGH. |
| ⚪ **Skip** | If the pin is busy or is not configured as an input, leave it unchanged. |
| 🔁 **Repeat** | Recheck at 15, 30, 45 and 60 seconds after the initial check. |
| 🟣 **Finish** | End the startup checks; shutdown cancels any pending checks. |

### Features

- ✅ Restores the front LED after boot.
- ✅ Rechecks GPIO 14 during the first minute of startup.
- ✅ Leaves GPIO 14 unchanged if another driver is using it.
- ✅ Keeps the native `RETROFLAG` power switch configuration.
- ✅ Backs up an existing `SUPERPI_LED` service.
- ✅ Records startup checks in a diagnostic log.
- ✅ Stops pending checks during shutdown without changing Power or Reset GPIOs.

## Requirements

| Component | Tested configuration |
| :--- | :--- |
| Hardware | Raspberry Pi 3 |
| Case | RetroFlag SUPERPi Case |
| Operating system | Batocera v44 |
| Power switch mode | `RETROFLAG` |
| Tools | `bash`, `pinctrl`, `gpioinfo`, `batocera-settings-get` and `batocera-services` |

> [!IMPORTANT]
> The native RetroFlag Safe Shutdown support must already be configured. This installer is an LED correction, not a replacement for the native power-switch controller. Other Batocera versions and case models have not been verified.

## Installation

### Step 1 — Download the script

Download [`fix_superpi_led_boot.sh`](./fix_superpi_led_boot.sh) from this repository and copy it to the `SHARE/system` folder on your Batocera device.

### Step 2 — Install via SSH

Connect to Batocera through SSH as root and run:

```bash
cd /userdata/system
bash fix_superpi_led_boot.sh
```

A successful installation displays:

```text
LED startup fix installed. Reboot and allow up to 60 seconds.
Check the log with: cat /tmp/superpi-led.log
```

### Step 3 — Reboot

After a successful installation, run:

```bash
reboot
```

> [!TIP]
> Allow up to 60 seconds after startup for the service to complete its checks.

## Verification and troubleshooting

### Check GPIO 14

```bash
pinctrl get 14
```

The expected state when the LED is on is an output driving high:

```text
14: op dh | hi // GPIO14 = output
```

### Check whether the service is enabled

```bash
batocera-services list user
```

Look for the following service entry:

```text
SUPERPI_LED *
```

The asterisk indicates that the service is enabled.

### View the diagnostic log

```bash
cat /tmp/superpi-led.log
```

| Log message | Explanation |
| :--- | :--- |
| `SUPERPI_LED started` | The service started. |
| `LED restored` | The GPIO was configured to turn on the LED. |
| `No change` | The pin was not in input mode and was left unchanged. |
| `GPIO14 is busy` | The pin is in use; the service skips the change. |
| `Startup checks completed` | The startup monitoring window ended. |

> [!WARNING]
> If GPIO 14 is reported as busy, do not force it. Check for conflicting GPIO services first. Never change the RetroFlag power-enable pin as part of this LED fix.

## Disable the fix

To stop the correction and prevent it from running on future boots:

```bash
batocera-services stop SUPERPI_LED
batocera-services disable SUPERPI_LED
reboot
```

This disables only the LED correction service. It does not disable the native `RETROFLAG` power switch mode.

## Developer

**Heloisa Lima**

Developer of the SUPERPi LED startup correction for Batocera v44.

**Project status:** LED operation confirmed on Raspberry Pi 3 with the RetroFlag SUPERPi Case. Power and Reset remain under the native RetroFlag controller; their physical behavior has not been separately documented as part of this LED test.

---

*Independent community fix — not an official RetroFlag or Batocera release.*
