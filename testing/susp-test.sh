#!/bin/bash
# Rekindle: Ruhezustand testen (Einstellungen nur bis zum naechsten Neustart)
#   sudo bash susp-test.sh a   -> SSD darf nicht in Tiefschlaf (d3cold aus), Schlafmodus deep
#   sudo bash susp-test.sh b   -> zusaetzlich Schlafmodus s2idle statt deep
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
NVME=/sys/bus/pci/devices/0000:01:00.0
case "$1" in
  a) echo 0 > $NVME/d3cold_allowed; echo deep > /sys/power/mem_sleep ;;
  b) echo 0 > $NVME/d3cold_allowed; echo s2idle > /sys/power/mem_sleep ;;
  *) echo "Bitte a oder b angeben"; exit 1 ;;
esac
echo "SSD d3cold_allowed: $(cat $NVME/d3cold_allowed)   Schlafmodus: $(cat /sys/power/mem_sleep)"
echo "Ruhezustand in 5 s. Danach 30 s warten, dann Taste druecken oder Ein-Schalter kurz."
sync; sleep 5
systemctl suspend
