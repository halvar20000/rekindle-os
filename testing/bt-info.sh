#!/bin/bash
# Rekindle: Bluetooth-Diagnose -> bt-11-5.txt (mit sudo, liest nur)
OUT=/mnt/server/Projects/os/testing/bt-11-5.txt
{
  echo "== Pakete"; dpkg -l | grep -E "bluez|bluetooth|blueman|pipewire|wireplumber" | awk '{print $1, $2, $3}'
  echo "== Dienst"; systemctl is-enabled bluetooth 2>&1; systemctl is-active bluetooth 2>&1
  echo "== rfkill"; rfkill list 2>&1
  echo "== hci"; ls /sys/class/bluetooth 2>&1; command -v hciconfig >/dev/null && hciconfig -a 2>&1
  echo "== bluetoothctl"; timeout 5 bluetoothctl show 2>&1 | head -20; timeout 5 bluetoothctl list 2>&1
  echo "== USB"; lsusb 2>/dev/null | grep -i -E "bluetooth|broadcom|apple" ; command -v lsusb >/dev/null || ls /sys/bus/usb/devices/*/product 2>/dev/null | xargs -r grep -H . | grep -i -E "blue|bcm|broadcom"
  echo "== Kernel"; journalctl -k -b --no-pager | grep -i -E "bluetooth|btusb|hci|bcm" | tail -30
  echo "== Firmware"; ls /lib/firmware/brcm/ 2>/dev/null | grep -i -E "bcm20|hcd" | head
  echo "== bluetoothd-Log"; journalctl -b -u bluetooth --no-pager | tail -15
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
