#!/bin/bash
# Rekindle: Discover-Diagnose -> discover-13-2.txt (letzte 15 Minuten)
OUT=/mnt/server/Projects/os/testing/discover-13-2.txt
{
  echo "== Pakete"; dpkg -l | grep -E "plasma-discover|packagekit|flatpak|appstream" | awk '{print $2, $3}'
  echo "== Dienste"; systemctl is-active packagekit polkit 2>&1
  echo "== Flatpak-Quellen"; flatpak remotes --show-details 2>&1 | cut -c1-120
  echo "== Prozesse"; pgrep -a -f "discover|packagekit|flatpak" | cut -c1-150
  echo "== Journal"; sudo journalctl --since "-15min" --no-pager -o short-precise 2>/dev/null \
    | grep -i -E "polkit|flatpak|discover|packagekit|PackageKit|appstream|apt" | grep -v "COMMAND=" | tail -60 | cut -c1-250
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
