#!/bin/bash
# Rekindle: Ruhezustand testen, Verdaechtige vorher abschalten (gilt nur bis Neustart)
#   w  -> WLAN-Treiber (brcmfmac) vorher entladen
#   t  -> WLAN + T1-Stapel (Touch Bar, Kamera, Touch ID-Netz) vorher entladen
#   i  -> wie w (nur WLAN aus, T1 bleibt), aber leichter Schlafmodus s2idle
#   s  -> wie t, aber leichter Schlafmodus s2idle statt deep (ohne Mac-Firmware)
# Vorher auf den Mac kopieren:  cp /mnt/server/Projects/os/testing/susp-test2.sh /tmp/
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
MODE="$1"; case "$MODE" in w|t|s|i) ;; *) echo "Bitte w, t, s oder i angeben"; exit 1 ;; esac

umount /mnt/server 2>/dev/null
echo 0 > /sys/bus/pci/devices/0000:01:00.0/d3cold_allowed
if [ "$MODE" = s ] || [ "$MODE" = i ]; then echo s2idle > /sys/power/mem_sleep; else echo deep > /sys/power/mem_sleep; fi
# Spurensuche: merkt sich im Uhrenchip, bei welchem Geraet es haengt (Uhr geht danach falsch, NTP korrigiert)
[ -w /sys/power/pm_trace ] && echo 1 > /sys/power/pm_trace && echo "pm_trace an"

modprobe -r brcmfmac_wcc brcmfmac && echo "WLAN-Treiber entladen"
if [ "$MODE" = t ] || [ "$MODE" = s ]; then
  systemctl stop tiny-dfr.service t1-touchid-auth.service t1bridge-keybag.service 2>/dev/null
  systemctl stop 't1-ncm-ready@*' 't1-xart-storage@*' 2>/dev/null
  modprobe -r appletbdrm hid_appletb_bl uvcvideo apple_t1_ncm && echo "T1-Treiber entladen"
fi

echo "REKINDLE-SUSPEND-TEST $MODE mem_sleep=$(cat /sys/power/mem_sleep) pm_trace=$(cat /sys/power/pm_trace 2>&1) d3cold=$(cat /sys/bus/pci/devices/0000:01:00.0/d3cold_allowed)" > /dev/kmsg
sync
echo "Ruhezustand in 5 s. Danach 30 s warten, dann Taste druecken."
sleep 5
systemctl suspend
sleep 15
echo "REKINDLE-RESUME-OK $MODE" > /dev/kmsg
echo "Wieder wach. Lade Treiber neu..."
modprobe brcmfmac
if [ "$MODE" = t ] || [ "$MODE" = s ]; then
  modprobe apple_t1_ncm; modprobe uvcvideo; modprobe hid_appletb_bl; modprobe appletbdrm
  systemctl restart touchbar-t1.service tiny-dfr.service 2>/dev/null
  echo "Falls Touch Bar oder Touch ID nicht wieder da sind: einfach neu starten."
fi
echo "Fertig."
