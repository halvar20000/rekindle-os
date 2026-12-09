#!/bin/bash
# Baut cutefish-installer aus der aktuellen Cutefish-Nightly-Quelle mit Rekindle-Branding.
# Im Build-chroot (Cutefish-Quellen eingetragen, deb + deb-src) ausführen:  bash build.sh [arbeitsordner]
# Ersetzt den Produktnamen "Cutefish" in allen sichtbaren Texten (Quellcode + Übersetzungen,
# msgid und msgstr gleich, damit die Übersetzungen weiter greifen) und das Logo.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); W=${1:-/build/cfi}
NAME="Rekindle OS"
REV=2   # +rekindleN, bei jeder Änderung an diesem Skript erhöhen
rm -rf "$W" && mkdir -p "$W" && cd "$W"
apt-get source -q cutefish-installer
apt-get build-dep -y -q cutefish-installer
cd cutefish-installer-*/
# Sichtbare Texte (nicht Namespaces, Bibliotheken, Pfade, D-Bus-Namen)
sed -i -E 's/(tr\("[^"]*)Cutefish/\1'"$NAME"'/g; s/(tr\("[^"]*)Cutefish/\1'"$NAME"'/g' src/*.cpp tests/capture.cpp
sed -i 's/"Installs Cutefish from the live system."/"Installs '"$NAME"' from the live system."/' src/main.cpp
sed -i 's/? "Cutefish"/? "Rekindle"/; s/== "\/" ? "Cutefish"/== "\/" ? "Rekindle"/' daemon/installjob.cpp
sed -i 's/"Cutefish Installer"/"'"$NAME"' Installer"/' daemon/keepawake.cpp tests/keepawake_test.cpp
sed -i -E '/^(msgid|msgstr|")/ s/Cutefish/'"$NAME"'/g' po/*.po
# Startmenü-Einträge ("Install Cutefish" unter Apps, Autostart im Live-System)
sed -i -E '/^(Name|GenericName|Comment)(\[[^]]*\])?=/ s/Cutefish/'"$NAME"'/g' data/*.desktop*
cp "$HERE/logo.svg" data/logo.svg
cp "$HERE/rekindle-cutefish-installer.pref" debian/ && echo "debian/rekindle-cutefish-installer.pref etc/apt/preferences.d/" >> debian/install
echo "Verbleibende Cutefish-Texte:"; grep -rn 'tr("[^"]*Cutefish' src || echo "  keine"
grep -n -E '^(Name|Comment).*Cutefish' data/*.desktop* || echo "  Startmenü: keine"
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-installer (%s+rekindle%s) unstable; urgency=medium\n\n  * Rekindle: Produktname "%s" in allen Texten, Rekindle-Logo, Partitionsname "Rekindle"; apt-Pin auf diese Fassung.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$REV" "$NAME" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
DEB_BUILD_OPTIONS=nocheck dpkg-buildpackage -us -uc -b
ls -1 ../*.deb
