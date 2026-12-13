#!/bin/bash
# Baut cutefish-filemanager aus dem eingefrorenen Cutefish-Quellpaket mit den Rekindle-Patches.
# Im Build-chroot ausführen:  bash build.sh <ordner-mit-.dsc> [arbeitsordner]
# (Das .dsc samt Tarball stammt aus dem Cutefish-Archiv, Stand wie packages/cutefish-freeze/FREEZE.txt.)
set -e
REV=3   # Rekindle-Revision: bei jeder Änderung an den Patches erhöhen
HERE=$(cd "$(dirname "$0")" && pwd); SRC=$(realpath "${1:?Ordner mit cutefish-filemanager_*.dsc}"); W=${2:-/build/cfm-pkg}
rm -rf "$W" && mkdir -p "$W" && cd "$W"
cp "$SRC"/cutefish-filemanager_*.dsc "$SRC"/cutefish-filemanager_*.tar.* .
dpkg-source -x --no-check cutefish-filemanager_*.dsc >/dev/null
cd cutefish-filemanager-*/
apt-get build-dep -y -q .
mkdir -p debian/patches
for p in rekindle-make-alias.patch rekindle-finder-look.patch; do cp "$HERE/$p" debian/patches/ && echo "$p" >> debian/patches/series; done
cp "$HERE/rekindle-cutefish-filemanager.pref" debian/
INST=debian/cutefish-filemanager.install; [ -f "$INST" ] || INST=debian/install
echo "debian/rekindle-cutefish-filemanager.pref etc/apt/preferences.d/" >> "$INST"
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-filemanager (%s+rekindle%s) unstable; urgency=medium\n\n  * Rekindle: „Alias erstellen“ im Kontextmenü und im Menü Datei; mit ⌥⌘\n    oder Strg+Umschalt ziehen legt einen Alias an; in schreibgeschützten Ordnern\n    kommt der Alias auf den Schreibtisch; apt-Pin auf diese Fassung.\n  * Rekindle: Werkzeugleiste mit Symbole/Liste und Sortieren, ⌘1/⌘2, Seitenleiste\n    mit einem Abschnitt „Orte“ und dem Papierkorb am Ende wie im Finder.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$REV" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
dpkg-buildpackage -us -uc -b -j"$(nproc)"
ls -1 ../*.deb
