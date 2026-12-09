#!/bin/bash
# Rekindle: Infos fuer rekindle-desktop (Systemname, Sprache, Flatpak) -> desktop-13-2.txt
# Ohne sudo starten.
OUT=/mnt/server/Projects/os/testing/desktop-13-2.txt
{
  echo "== os-release"; ls -la /etc/os-release /usr/lib/os-release; cat /etc/os-release
  echo "== Besitzer"; dpkg -S /usr/lib/os-release /etc/os-release /etc/issue /etc/lsb-release 2>&1
  dpkg-divert --list 2>/dev/null | grep -i -E "os-release|issue|lsb"
  echo "== lsb_release"; lsb_release -a 2>&1
  echo "== Sprache System"; cat /etc/default/locale 2>&1; locale -a 2>&1 | head -20
  echo "== Sprache Sitzung"; locale; env | grep -E "^(LANG|LANGUAGE|LC_)" 
  echo "== Cutefish-Spracheinstellung"; ls ~/.config | grep -i -E "cutefish|locale|plasma" ; grep -r -i -E "lang|locale" ~/.config/cutefish* 2>/dev/null | head
  echo "== KDE-Sprache"; cat ~/.config/plasma-localerc 2>&1
  echo "== Flatpak"; flatpak --version; ls /etc/flatpak/remotes.d /usr/share/flatpak/remotes.d 2>&1; flatpak remotes 2>&1
  echo "== Cutefish-Pakete"; dpkg -l | grep -i cutefish | awk '{print $2, $3}' | head -40
  echo "== Paketquellen"; grep -rh "^deb\|^URIs\|^Suites" /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null
} > "$OUT" 2>&1
echo "Gespeichert: $OUT"
