#!/bin/bash
# Baut cutefish-settings mit den Rekindle-Patches.
#   bash build.sh <ordner-mit-.dsc> [arbeitsordner]
# Das Quellpaket kommt ohne Cutefish-Archiv aus Git (Stand passend zum eingefrorenen Toolkit/Framework):
#   VER=1.0~git20261206163027.faf9f87-1+ci20261208060012 tools/cutefish-source-from-git.sh cutefish-settings <ordner>
# Ohne Ordner-Argument wie früher per apt-get source aus der Cutefish-Nightly (Build-chroot mit deb-src).
set -e
REV=4   # Rekindle-Revision: bei jeder Änderung an den Patches erhöhen
HERE=$(cd "$(dirname "$0")" && pwd)
if [ -n "${1:-}" ] && [ -d "$1" ]; then
    SRC=$(realpath "$1"); W=${2:-/build/cfs}
    rm -rf "$W" && mkdir -p "$W" && cd "$W"
    cp "$SRC"/cutefish-settings_*.dsc "$SRC"/cutefish-settings_*.tar.* .
    dpkg-source -x --no-check cutefish-settings_*.dsc >/dev/null
    cd cutefish-settings-*/
    apt-get build-dep -y -q .
else
    W=${1:-/build/cfs}
    rm -rf "$W" && mkdir -p "$W" && cd "$W"
    apt-get source -q cutefish-settings
    apt-get build-dep -y -q cutefish-settings
    cd cutefish-settings-*/
fi
mkdir -p debian/patches
for p in rekindle-about-name.patch rekindle-display-arrange.patch rekindle-three-finger-drag.patch rekindle-kbd-backlight.patch; do cp "$HERE/$p" debian/patches/ && echo "$p" >> debian/patches/series; done
# Übersetzungen der neuen Texte: angehängt statt gepatcht, damit neue Cutefish-Stände nicht daran scheitern.
for l in de fr; do grep -q "To rearrange displays" "po/$l.po" || cat "$HERE/rekindle-display-arrange.$l.po" >> "po/$l.po"; done
for l in de fr; do grep -q "Three-finger drag" "po/$l.po" || cat "$HERE/rekindle-three-finger-drag.$l.po" >> "po/$l.po"; done
for l in de fr; do grep -q '"Keyboard brightness"' "po/$l.po" || cat "$HERE/rekindle-kbd-backlight.$l.po" >> "po/$l.po"; done
cp "$HERE/rekindle-cutefish-settings.pref" debian/ && echo "debian/rekindle-cutefish-settings.pref etc/apt/preferences.d/" >> debian/install
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-settings (%s+rekindle%s) unstable; urgency=medium\n\n  * Rekindle: About zeigt den Systemnamen aus os-release; apt-Pin auf diese Fassung.\n  * Rekindle: Bildschirme wie am Mac anordnen (Vorschau mit Hintergrundbild, ziehen und\n    andocken, Menüleiste ziehen, mit Wahltaste ziehen zum Spiegeln).\n  * Rekindle: Trackpad-Schalter „Mit drei Fingern ziehen“.\n  * Rekindle: Regler Tastaturbeleuchtung 0–100 %% unter Tastatur.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$REV" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
dpkg-buildpackage -us -uc -b -j"$(nproc)"
ls -1 ../*.deb
