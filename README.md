# 🎮 RetroFlag SUPERPi LED Fix

**Bring the front LED back to life after Batocera finishes booting.**

![Batocera](https://img.shields.io/badge/Batocera-v44-2563eb?style=for-the-badge)
![Raspberry Pi](https://img.shields.io/badge/Raspberry_Pi-3-c51a4a?style=for-the-badge&logo=raspberrypi&logoColor=white)
![Shell](https://img.shields.io/badge/Shell-Bash-16a34a?style=for-the-badge&logo=gnubash&logoColor=white)
![Status](https://img.shields.io/badge/LED-Fix_confirmed-059669?style=for-the-badge)

---

[![Português Brasil](https://img.shields.io/badge/Idioma-Portugu%C3%AAs%20BR-009739?style=for-the-badge&logo=googletranslate&logoColor=white)](./README.pt-BR.md)

---

> [!NOTE]
> The developer was notified, and It will already be fixed in **Batocera v45**.

> [!NOTE]
> Developed for the RetroFlag SUPERPi Case running Batocera v44 on Raspberry Pi 3. 

---

## 📖 Table of Contents

- 🔴 [The problem](#the-problem)
- 🟢 [How it works](#how-it-works)
- 🧰 [Requirements](#requirements)
- 🚀 [Installation](#installation)
- ♻️ [Disable the fix](#disable-the-fix)
- 👩‍💻 [Developer](#developer)

---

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

---

### Features

- ✅ Restores the front LED after boot.
- ✅ Rechecks GPIO 14 during the first minute of startup.
- ✅ Leaves GPIO 14 unchanged if another driver is using it.
- ✅ Keeps the native `RETROFLAG` power switch configuration.
- ✅ Backs up an existing `SUPERPI_LED` service.
- ✅ Records startup checks in a diagnostic log.
- ✅ Stops pending checks during shutdown without changing Power or Reset GPIOs.

---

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

---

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

---

> [!WARNING]
> If GPIO 14 is reported as busy, do not force it. Check for conflicting GPIO services first. Never change the RetroFlag power-enable pin as part of this LED fix.

---

## Disable the fix

To stop the correction and prevent it from running on future boots:

```bash
batocera-services stop SUPERPI_LED
batocera-services disable SUPERPI_LED
reboot
```

This disables only the LED correction service. It does not disable the native `RETROFLAG` power switch mode.

---

## Developer

**Heloisa Lima**

Developer of the SUPERPi LED startup correction for Batocera v44.

---

*Independent community fix — not an official RetroFlag or Batocera release.*
