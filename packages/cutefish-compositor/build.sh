#!/bin/bash
# Baut cutefish-compositor aus dem eingefrorenen Cutefish-Quellpaket mit den Rekindle-Patches.
# Im Build-chroot ausführen:  bash build.sh <ordner-mit-.dsc> [arbeitsordner]
# (Das .dsc samt orig/debian-Tarball stammt aus dem Cutefish-Archiv, Stand wie testing/pkg/cutefish-freeze.)
set -e
REV=14  # Rekindle-Revision: bei jeder Änderung an den Patches erhöhen
HERE=$(cd "$(dirname "$0")" && pwd); SRC=$(realpath "${1:?Ordner mit cutefish-compositor_*.dsc}"); W=${2:-/build/ccomp-pkg}
rm -rf "$W" && mkdir -p "$W" && cd "$W"
cp "$SRC"/cutefish-compositor_*.dsc "$SRC"/cutefish-compositor_*.tar.xz .
dpkg-source -x --no-check cutefish-compositor_*.dsc >/dev/null
cd cutefish-compositor-*/
apt-get build-dep -y -q .
mkdir -p debian/patches
for p in rekindle-screenshot-thumbnail.patch rekindle-dock-folders.patch rekindle-airplay-controls.patch rekindle-drag-alias.patch rekindle-window-tiling.patch rekindle-three-finger-drag.patch rekindle-nearby-unlock.patch; do cp "$HERE/$p" debian/patches/ && echo "$p" >> debian/patches/series; done
cp "$HERE/rekindle-cutefish-compositor.pref" debian/
echo "debian/rekindle-cutefish-compositor.pref etc/apt/preferences.d/" >> debian/cutefish-compositor.install 2>/dev/null || true
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-compositor (%s+rekindle%s) unstable; urgency=medium\n\n  * Rekindle: Vorschaubild unten rechts nach einem Bildschirmfoto (ziehen, klicken,\n    bleibt 15 s bzw. Screenshot/PreviewSeconds in shell.conf); Launchpad-Ordner im\n    Dock; AirPlay-Geräte im Ton-Menü und im Kontrollzentrum; nicht installierte Apps\n    und Ordner bleiben in Dock und Launchpad gespeichert;\n    Dock und Launchpad laden Änderungen von Rekindle Connect sofort;\n    ⌥⌘ oder Strg+Umschalt beim Ziehen meldet „ask“ (Alias in Files);\n    Fenster in Ecken ziehen = Viertel, ⌃⌥ + Pfeile/↩ ordnen Fenster an;\n    mit drei Fingern ziehen (Touchpad/threeFingerDrag), Schreibtisch-Wischen dann mit vier;\n    Sperrbildschirm mit gekoppeltem Handy oder Uhr entsperren (rekindle-unlock);\n    apt-Pin auf diese Fassung.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$REV" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
dpkg-buildpackage -us -uc -b -j"$(nproc)"
ls -1 ../*.deb
