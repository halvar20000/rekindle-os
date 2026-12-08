#!/bin/bash
# Rekindle: Ruhezustand fuer MacBookPro13,x dauerhaft einrichten (getestet: Test I)
#  - leichter Schlafmodus s2idle (deep/S3 haengt beim Aufwachen in der Mac-Firmware)
#  - SSD-Tiefschlaf (d3cold) aus, bei jedem Start
#  - vor dem Schlafen: Netzfreigaben aushaengen, WLAN-Treiber entladen
#  - nach dem Aufwachen: WLAN-Treiber laden
#  (Tastaturlicht wird NICHT mehr angefasst: das Schreiben darauf hat den Schlaf blockiert)
# Rueckgaengig: sudo bash sleep-fix.sh --remove
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }

F1=/etc/systemd/sleep.conf.d/50-rekindle-mac.conf
F2=/etc/udev/rules.d/60-rekindle-nvme-d3cold.rules
F3=/usr/local/lib/rekindle/mac-sleep
F4=/etc/systemd/system/rekindle-mac-sleep.service
OLD=/usr/lib/systemd/system-sleep/rekindle-mac

if [ "$1" = --remove ]; then
  systemctl disable rekindle-mac-sleep.service 2>/dev/null
  rm -f "$F1" "$F2" "$F3" "$F4" "$OLD"; systemctl daemon-reload; udevadm control --reload
  echo "Entfernt (wirkt nach Neustart vollstaendig)."; exit 0
fi

mkdir -p /etc/systemd/sleep.conf.d
cat > "$F1" <<'EOF'
[Sleep]
MemorySleepMode=s2idle
EOF

cat > "$F2" <<'EOF'
# Apple-NVMe (MacBookPro13,x/14,x) wacht aus D3cold nicht auf
ACTION=="add|bind", SUBSYSTEM=="pci", DRIVER=="nvme", ATTR{vendor}=="0x106b", ATTR{d3cold_allowed}="0"
# T1/iBridge (Touch Bar) soll den Mac nicht aufwecken; Tastatur, Trackpad und Deckel wecken weiter
ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="05ac", ATTR{idProduct}=="8600", ATTR{power/wakeup}="disabled"
EOF

mkdir -p "$(dirname "$F3")"
cat > "$F3" <<'EOF'
#!/bin/sh
# Rekindle: Mac-Hardware vor/nach dem Ruhezustand. Jeder Schritt mit Zeitlimit, damit nie etwas blockiert.
log() { echo "rekindle-mac $*" > /dev/kmsg; }
case "$1" in
  pre)
    log "pre start"
    timeout 5 umount -a -l -t cifs 2>/dev/null
    # BCM43602-Firmware ueberlebt das Aufwachen nicht immer (Timeouts) -> Treiber neu laden
    timeout 10 modprobe -r brcmfmac_wcc brcmfmac 2>/dev/null
    log "pre ok"
    ;;
  post)
    log "post start"
    timeout 15 modprobe brcmfmac 2>/dev/null
    log "post ok"
    ;;
esac
exit 0
EOF
chmod 755 "$F3"
rm -f "$OLD"

# Als Dienst statt system-sleep-Hook (der Hook wurde auf dem 13,2 nicht ausgefuehrt):
# Start = vor dem Schlafen, Stop = nach dem Aufwachen
cat > "$F4" <<'EOF'
[Unit]
Description=Rekindle: Mac-Hardware vor/nach dem Ruhezustand
Before=sleep.target
StopWhenUnneeded=yes

[Service]
Type=oneshot
RemainAfterExit=yes
TimeoutSec=20
ExecStart=/usr/local/lib/rekindle/mac-sleep pre
ExecStop=/usr/local/lib/rekindle/mac-sleep post

[Install]
WantedBy=sleep.target
EOF

systemctl daemon-reload
systemctl enable rekindle-mac-sleep.service
udevadm control --reload
# sofort wirksam, ohne Neustart
for d in /sys/bus/pci/devices/*; do
  [ "$(cat $d/vendor)" = 0x106b ] && [ "$(basename "$(readlink $d/driver 2>/dev/null)")" = nvme ] && echo 0 > $d/d3cold_allowed && echo "d3cold aus: $d"
done
echo s2idle > /sys/power/mem_sleep
for u in /sys/bus/usb/devices/*; do
  [ "$(cat $u/idVendor 2>/dev/null)" = 05ac ] && [ "$(cat $u/idProduct)" = 8600 ] && echo disabled > $u/power/wakeup && echo "Touch Bar weckt nicht mehr: $u"
done
echo "Schlafmodus: $(cat /sys/power/mem_sleep)"
systemctl is-enabled rekindle-lock-on-sleep.service
echo "Fertig."
