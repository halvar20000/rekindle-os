#!/bin/bash
# Rekindle: Zeitablauf von Einschlafen/Aufwachen des aktuellen Starts -> wake-13-2.txt
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten"; exit 1; }
OUT=/mnt/server/Projects/os/testing/wake-13-2.txt
journalctl -b -o short-precise --no-pager \
  | grep -E 'PM: suspend|rekindle-(mac|kbd)|Starting rekindle|Finished rekindle|Lid (closed|opened)|Session state|key pressed|systemd-sleep|s2idle|ACPI: (button|PM)|applespi|appletbdrm|i915.*(resume|error)|Display recovery|wake' \
  | tail -60 > "$OUT"
echo "Gespeichert: $OUT ($(wc -l < "$OUT") Zeilen)"
