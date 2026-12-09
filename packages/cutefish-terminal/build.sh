#!/bin/bash
# Baut cutefish-terminal aus der aktuellen Cutefish-Nightly-Quelle mit dem Rekindle-Patch.
# Im Build-chroot (Cutefish-Quellen eingetragen, deb + deb-src) ausführen:  bash build.sh [arbeitsordner]
set -e
HERE=$(cd "$(dirname "$0")" && pwd); W=${1:-/build/cft}
rm -rf "$W" && mkdir -p "$W" && cd "$W"
apt-get source -q cutefish-terminal
apt-get build-dep -y -q cutefish-terminal
cd cutefish-terminal-*/
mkdir -p debian/patches && cp "$HERE/rekindle-cua-copy-paste.patch" debian/patches/ && echo rekindle-cua-copy-paste.patch >> debian/patches/series
cp "$HERE/rekindle-cutefish-terminal.pref" debian/ && echo "debian/rekindle-cutefish-terminal.pref etc/apt/preferences.d/" >> debian/install
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-terminal (%s+rekindle1) unstable; urgency=medium\n\n  * Rekindle: Strg+Einfg/Umschalt+Einfg kopieren und einfügen; apt-Pin auf diese Fassung.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
dpkg-buildpackage -us -uc -b
ls -1 ../*.deb
