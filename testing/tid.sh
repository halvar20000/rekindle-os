#!/bin/bash
# Rekindle: Touch ID (T1) installieren und vorbereiten. Ändert KEINE Anmeldung (PAM).
# Aufruf: sudo bash tid.sh
LOG=/mnt/server/Projects/os/testing/tid-13-2.txt
exec > >(tee "$LOG") 2>&1
[ "$(id -u)" = 0 ] || { echo "bitte mit sudo"; exit 1; }
REAL_USER=${SUDO_USER:?bitte mit sudo aus dem normalen Benutzer starten}
D=/mnt/server/Projects/os/testing/pkg/touchid
uname -r
echo "USB-Konfiguration: $(cat /sys/bus/usb/devices/1-3/bConfigurationValue)  (muss 2 sein)"
systemctl is-active tiny-dfr touchbar-t1

echo "== 1. Pakete (ohne PAM-Modul)"
apt-get install -y --no-install-recommends linux-headers-$(uname -r) \
  $D/libfprint-2-2_*.deb $D/fprintd_*.deb $D/rekindle-t1-touchid_*.deb 2>&1 | grep -v "^Get:\|^Selecting\|^Preparing\|^Unpacking" | tail -25
usermod -aG t1bridge "$REAL_USER"
dkms status apple-t1-ncm

echo "== 2. Private Netzverbindung zum T1"
modprobe apple_t1_ncm && sleep 4
ls -l /sys/bus/usb/devices/1-3:2.4/driver 2>&1
ip -br link | grep -v -E "^lo|wlp|tailscale"
systemctl list-units --no-pager 't1-*' 't1bridge*' | head -20

echo "== 3. Apple-Gerätedaten importieren"
systemctl start t1bridge-import.service; RC=$?
systemctl status t1bridge-import.service --no-pager 2>&1 | tail -6
if [ $RC != 0 ]; then
  echo "-- automatischer Import fehlgeschlagen, nehme die Sicherung"
  SRC=/mnt/server/Projects/Mac-Firmware/MacBookPro13,2/APPLE-Sicherung/EMBEDDEDOS/FDRData
  TMP=$(mktemp -d /root/fdr.XXXX); install -m600 "$SRC" "$TMP/FDRData"
  t1bridge machine-data import --from "$TMP/FDRData"; echo "Import-Exit: $?"
  shred -u "$TMP/FDRData" 2>/dev/null; rm -rf "$TMP"
fi

echo "== 4. Status"
t1bridge status 2>&1
fprintd-list "$REAL_USER" 2>&1 | head -5
echo ENDE
