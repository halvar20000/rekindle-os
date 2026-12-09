#!/bin/bash
# Rekindle: Discover aus dem Terminal starten und Meldungen mitschreiben -> discover-run-13-2.txt
# NICHT mit sudo starten. Discover nach ~40 s schliessen.
OUT=/mnt/server/Projects/os/testing/discover-run-13-2.txt
{
  echo "== Qt-Netzwerkinformation"; ls /usr/lib/x86_64-linux-gnu/qt6/plugins/networkinformation/ 2>&1
  echo "== Discover-Backends"; ls /usr/lib/x86_64-linux-gnu/qt6/plugins/discover/ 2>&1
  echo "== Discover-Ausgabe"
  QT_LOGGING_RULES="org.kde.plasma.libdiscover*=true;kf.*=false" timeout 60 plasma-discover 2>&1 | grep -v -i "qml\|binding loop" | tail -80
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
