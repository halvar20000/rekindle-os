#!/bin/bash
# Rekindle: WLAN-Diagnose -> Server (privat, enthält Netznamen; nicht ins Repo)
OUT=/mnt/server/Projects/os/testing/wlan-13-2.txt
{
echo "== Kernel/Startparameter"; uname -r; cat /proc/cmdline
echo; echo "== Chip und Treiber"; lspci -nnk | grep -A3 -i -E "network|wireless"
echo; echo "== Geräte"; nmcli -f DEVICE,TYPE,STATE,CONNECTION device
echo; echo "== Gespeicherte Verbindungen"; nmcli -f NAME,TYPE,AUTOCONNECT connection show
W=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2=="wifi"{print $1; exit}')
echo; echo "== Sichtbare Netze ($W)"; nmcli -f SSID,SECURITY,SIGNAL,FREQ device wifi list ifname "$W" 2>&1 | head -15
echo; echo "== WLAN-Einstellungen der Verbindungen"
for c in $(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-11-wireless"{print $1}'); do
  echo "-- $c"; nmcli -f 802-11-wireless-security.key-mgmt,802-11-wireless-security.pmf,802-11-wireless.band,802-11-wireless.mac-address-randomization connection show "$c" 2>&1
done
echo; echo "== Kernel (brcmfmac)"; journalctl -b -k --no-pager | grep -i -E "brcm|dmar|ieee80211|wlp" | tail -40
echo; echo "== NetworkManager / wpa_supplicant"; journalctl -b -u NetworkManager -u wpa_supplicant --no-pager | grep -v -i "dhcp6\|tailscale" | tail -80
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
