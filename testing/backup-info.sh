#!/bin/bash
# Rekindle: Inhalt der Fedora-Sicherung anzeigen (liest nur) -> backup-11-5.txt
# Aufruf ohne sudo:  bash backup-info.sh [pfad-zur-sicherung]
B=${1:-/mnt/server/Backup-Fedora-11_5}
OUT=/mnt/server/Projects/os/testing/backup-11-5.txt
{
  echo "== Sicherung: $B"; ls -la "$B" 2>&1
  echo "== Ebene 2"; find "$B" -mindepth 1 -maxdepth 2 \( -type d -o -type f \) 2>/dev/null | head -80
  echo "== Größen (Ebene 1-3)"; du -h --max-depth=3 "$B" 2>/dev/null | sort -h | tail -40
  echo "== Archive"; find "$B" -maxdepth 3 -type f \( -name "*.tar*" -o -name "*.zip" -o -name "*.img" -o -name "*.7z" \) -exec ls -la {} \; 2>/dev/null
  echo "== Platz hier"; df -h "$HOME" | tail -1
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
