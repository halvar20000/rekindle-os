#!/bin/bash
# Baut cutefish-filemanager aus dem eingefrorenen Cutefish-Quellpaket mit den Rekindle-Patches.
# Im Build-chroot ausführen:  bash build.sh <ordner-mit-.dsc> [arbeitsordner]
# (Das .dsc samt Tarball stammt aus dem Cutefish-Archiv, Stand wie packages/cutefish-freeze/FREEZE.txt.)
set -e
REV=15  # Rekindle-Revision: bei jeder Änderung an den Patches erhöhen
HERE=$(cd "$(dirname "$0")" && pwd); SRC=$(realpath "${1:?Ordner mit cutefish-filemanager_*.dsc}"); W=${2:-/build/cfm-pkg}
rm -rf "$W" && mkdir -p "$W" && cd "$W"
cp "$SRC"/cutefish-filemanager_*.dsc "$SRC"/cutefish-filemanager_*.tar.* .
dpkg-source -x --no-check cutefish-filemanager_*.dsc >/dev/null
cd cutefish-filemanager-*/
# Rekindle: Quick Look spielt Filme und Musik über libmpv (nur die Header zum Bauen,
# die Bibliothek wird erst beim Abspielen geladen und ist deshalb nur empfohlen).
sed -i 's/^Build-Depends:/Build-Depends: libmpv-dev,/' debian/control
grep -q '^Recommends:' debian/control || sed -i '/^Package: cutefish-filemanager$/a Recommends: libmpv2' debian/control
apt-get build-dep -y -q .
mkdir -p debian/patches
for p in rekindle-make-alias.patch rekindle-finder-look.patch rekindle-tags.patch rekindle-recents.patch rekindle-share-more.patch rekindle-groups.patch rekindle-columns.patch rekindle-desktop-screens.patch rekindle-quicklook.patch rekindle-view-shortcuts.patch; do cp "$HERE/$p" debian/patches/ && echo "$p" >> debian/patches/series; done
cp "$HERE/rekindle-cutefish-filemanager.pref" debian/
INST=debian/cutefish-filemanager.install; [ -f "$INST" ] || INST=debian/install
echo "debian/rekindle-cutefish-filemanager.pref etc/apt/preferences.d/" >> "$INST"
# Rekindle: die Punkte der Farb-Tags für Menüs und Seitenleiste (hicolor, Kontext Emblems)
mkdir -p debian/rekindle-tags && cp "$HERE"/tags/rekindle-tag-*.svg debian/rekindle-tags/
echo "debian/rekindle-tags/*.svg usr/share/icons/hicolor/scalable/emblems/" >> "$INST"
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-filemanager (%s+rekindle%s) unstable; urgency=medium\n\n  * Rekindle: „Alias erstellen“ im Kontextmenü und im Menü Datei; mit ⌥⌘\n    oder Strg+Umschalt ziehen legt einen Alias an; in schreibgeschützten Ordnern\n    kommt der Alias auf den Schreibtisch; apt-Pin auf diese Fassung.\n  * Rekindle: Werkzeugleiste mit Symbole/Liste und Sortieren, ⌘1/⌘2, Seitenleiste\n    mit einem Abschnitt „Orte“ und dem Papierkorb am Ende wie im Finder.\n  * Rekindle: Farb-Tags wie im Finder (user.xdg.tags): Punkte an den Dateien,\n    Kontextmenü und Tag-Knopf, Seitenleisten-Abschnitt „Tags“.\n  * Rekindle: „Zuletzt benutzt“ oben in der Seitenleiste (recently-used.xbel und\n    kürzlich geänderte Dateien); Files trägt geöffnete Dateien dort ein.\n  * Rekindle: Teilen-Knopf (E-Mail, Bluetooth, Pfad kopieren) und Mehr-Menü (…)\n    in der Werkzeugleiste, „Teilen“ auch im Kontextmenü.\n  * Rekindle: Gruppieren nach Art oder Datum (Sortieren-Knopf, Ansicht › Sortieren).\n  * Rekindle: Spaltenansicht (⌘3) mit Dateivorschau in der letzten Spalte.\n  * Rekindle: Schreibtisch auf jedem Bildschirm, Symbole zwischen den Bildschirmen\n    ziehen; Standard ist der Hauptbildschirm mit der Menüleiste.\n  * Rekindle: Vorschau mit der Leertaste zeigt PDF-Seiten und spielt Filme und\n    Musik direkt ab (libmpv).\n  * Rekindle: ⌘1/⌘2/⌘3 schalten zwischen Symbolen, Liste und Spalten um.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$REV" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
dpkg-buildpackage -us -uc -b -j"$(nproc)"
ls -1 ../*.deb
