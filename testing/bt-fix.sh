#!/bin/bash
# Rekindle: Bluetooth (Apple 05ac:8290, BCM20702) wiederbeleben, Schritt für Schritt.  sudo bash bt-fix.sh
OUT=/mnt/server/Projects/os/testing/bt-fix-11-5.txt
exec > >(tee "$OUT") 2>&1
ok() { hciconfig hci0 2>/dev/null | grep -q "UP RUNNING" && hciconfig hci0 | grep -q -v "00:00:00:00:00:00"; }
show() { hciconfig hci0 2>&1 | sed -n '1,3p'; journalctl -k --since "-20s" --no-pager | grep -i -E "hci0|btusb|bcm" | tail -4; }
echo "== 1. Treiber neu laden"
modprobe -r btusb; sleep 2; modprobe btusb; sleep 4; hciconfig hci0 up 2>&1; sleep 1; show
if ! hciconfig hci0 | grep -q "UP RUNNING"; then
  echo "== 2. USB-Gerät neu anmelden (ohne Energiesparen)"
  echo 'options btusb enable_autosuspend=n' > /etc/modprobe.d/rekindle-btusb.conf
  D=$(grep -l 8290 /sys/bus/usb/devices/*/idProduct | head -1 | xargs dirname)
  echo on > $D/power/control 2>/dev/null
  modprobe -r btusb; echo 0 > $D/authorized; sleep 2; echo 1 > $D/authorized; sleep 2; modprobe btusb; sleep 4
  hciconfig hci0 up 2>&1; sleep 1; show
fi
echo "== Ergebnis"; hciconfig hci0 2>&1 | head -3; timeout 5 bluetoothctl show 2>&1 | head -6
