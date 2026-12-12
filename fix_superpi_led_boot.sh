#!/bin/bash
# Developer: Heloisa Lima https://github.com/heloisatech
# RetroFlag SUPERPi Case / Raspberry Pi 3 / Batocera v44
# Keep RETROFLAG and restore the LED after the system finishes booting.
set -e
SERVICE=/userdata/system/services/SUPERPI_LED
[ "$(batocera-settings-get system.power.switch)" = RETROFLAG ] || {
    echo "RETROFLAG is not active."; exit 1;
}

mkdir -p "$(dirname "$SERVICE")"
if [ -f "$SERVICE" ]; then
    BACKUP=$(mktemp /userdata/system/SUPERPI_LED.backup.XXXXXX)
    cp "$SERVICE" "$BACKUP"
    echo "Previous service backed up: $BACKUP"
fi

cat > "$SERVICE" <<'SCRIPT'
#!/bin/bash
# Startup-only LED fix; never changes the power or reset GPIOs.
LOG=/tmp/superpi-led.log
ACTIVE=/tmp/superpi-led.active

case "${1:-}" in
start)
    token=$$
    echo "$token" > "$ACTIVE"
    echo "$(date) - SUPERPI_LED started" > "$LOG"
    (
        trap '' HUP
        # Check immediately and again during the first 60 seconds.
        for delay in 0 15 15 15 15; do
            sleep "$delay"
            [ "$(cat "$ACTIVE" 2>/dev/null)" = "$token" ] || exit 0
            [ ! -e /tmp/shutdown.please ] && [ ! -e /tmp/poweroff.please ] || exit 0
            [ "$(batocera-settings-get system.power.switch)" = RETROFLAG ] || exit 0
            info=$(gpioinfo -c gpiochip0 14) || continue
            case "$info" in
                *consumer=*|*"[used]"*) echo "$(date) - GPIO14 is busy: $info"; continue ;;
            esac
            state=$(pinctrl get 14) || continue
            case "$state" in
                "14: ip "*)
                    pinctrl set 14 op dh
                    echo "$(date) - LED restored: $(pinctrl get 14)"
                    ;;
                *) echo "$(date) - No change: $state" ;;
            esac
        done
        echo "$(date) - Startup checks completed."
    ) </dev/null >> "$LOG" 2>&1 &
    ;;
stop)
    # Cancel pending startup checks without changing the LED or power signals.
    rm -f "$ACTIVE"
    ;;
esac
SCRIPT

chmod +x "$SERVICE"
bash -n "$SERVICE"
batocera-services enable SUPERPI_LED
"$SERVICE" start
echo "LED startup fix installed. Reboot and allow up to 60 seconds."
echo "Check the log with: cat /tmp/superpi-led.log"
