#!/bin/bash
# Rekindle: Versuch - Tastaturlicht im Ruhezustand aus (eigener Dienst mit 5-s-Limit)
# Rueckgaengig: sudo bash kbd-sleep.sh --remove
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
U=/etc/systemd/system/rekindle-kbd-sleep.service
if [ "$1" = --remove ]; then
  systemctl disable rekindle-kbd-sleep.service; rm -f "$U"; systemctl daemon-reload; echo "Entfernt."; exit 0
fi
cat > "$U" <<'EOF'
[Unit]
Description=Rekindle: Tastaturlicht im Ruhezustand aus
Before=sleep.target
StopWhenUnneeded=yes

[Service]
Type=oneshot
RemainAfterExit=yes
TimeoutSec=5
ExecStart=/bin/sh -c 'L=$(ls /sys/class/leds/*kbd_backlight/brightness | head -1); cat "$L" > /run/rekindle-kbd; echo "rekindle-kbd pre war=$(cat /run/rekindle-kbd)" > /dev/kmsg; echo 0 > "$L"; echo "rekindle-kbd aus" > /dev/kmsg'
ExecStop=/bin/sh -c 'L=$(ls /sys/class/leds/*kbd_backlight/brightness | head -1); [ -f /run/rekindle-kbd ] && cat /run/rekindle-kbd > "$L"; echo "rekindle-kbd wieder an" > /dev/kmsg'

[Install]
WantedBy=sleep.target
EOF
systemctl daemon-reload
systemctl enable rekindle-kbd-sleep.service
echo "Eingerichtet."
