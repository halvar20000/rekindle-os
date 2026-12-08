#!/bin/bash
# Sucht den letzten Start mit Kernel 7.x und speichert dessen Meldungen auf dem Server.
OUT=/mnt/server/Projects/os/testing/kernel7-crash-13-2.txt
for n in -1 -2 -3 -4 -5; do
  if journalctl -b "$n" -k --no-pager 2>/dev/null | head -5 | grep -q "Linux version 7\."; then
    { echo "== Start $n"; journalctl -b "$n" -k --no-pager
      echo; echo "== Warnungen"; journalctl -b "$n" -p warning --no-pager | tail -300; } > "$OUT"
    echo "Gespeichert: Start $n -> $OUT"; exit 0
  fi
done
echo "Kein Start mit Kernel 7 im Protokoll gefunden."
journalctl --list-boots | tail -5
