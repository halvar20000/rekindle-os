#!/bin/bash
# Rekindle: Wo legt Cutefish Hintergrund, Logo und Design fest? -> look-11-5.txt (ohne sudo, liest nur)
OUT=/mnt/server/Projects/os/testing/look-11-5.txt
{
  echo "== Benutzer-Konfig"; ls -la ~/.config/cutefishos ~/.config/cutefish 2>&1
  for f in ~/.config/cutefishos/*.conf ~/.config/cutefish/*.conf; do [ -f "$f" ] && { echo "-- $f"; cat "$f"; }; done
  echo "== System-Vorgaben"; ls -la /etc/xdg/cutefishos /etc/cutefishos /usr/share/cutefishos 2>&1
  for f in /etc/xdg/cutefishos/*.conf /etc/cutefishos/*.conf; do [ -f "$f" ] && { echo "-- $f"; cat "$f"; }; done
  echo "== Hintergründe"; dpkg -L cutefish-wallpapers | grep -v "/$" | head -30; ls -la /usr/share/backgrounds 2>&1
  echo "== Logo/Launcher-Icons"; for p in cutefish-dock cutefish-statusbar cutefish-launcher cutefish-core cutefish-desktop cutefish-settings cutefish-icon-theme; do dpkg -L $p 2>/dev/null | grep -i -E "logo|launcher|cutefish\.(svg|png)|start-here|distributor|about|\.conf$|\.json$" | head -15 | sed "s|^|$p: |"; done
  echo "== Dateien mit 'Cutefish' als Text in Desktop-Programmen"; for b in /usr/bin/cutefish-dock /usr/bin/cutefish-statusbar /usr/bin/cutefish-launcher /usr/bin/cutefish-settings; do [ -x "$b" ] && echo "$b: $(strings "$b" | grep -i -E "logo|\.svg|os-release|qrc:/.*images" | head -8 | tr '\n' ' ')"; done
  echo "== Laufende Desktop-Prozesse"; pgrep -a cutefish | cut -c1-120
  echo "== Theme/Icons"; gsettings get org.gnome.desktop.interface icon-theme 2>&1; ls /usr/share/icons
  echo "== cutefish-desktop Inhalt"; dpkg -L cutefish-desktop | grep -v "/$" | head -40
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
