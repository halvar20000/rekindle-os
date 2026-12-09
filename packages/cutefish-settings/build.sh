#!/bin/bash
# Baut cutefish-settings aus der aktuellen Cutefish-Nightly-Quelle mit dem Rekindle-Patch.
# Im Build-chroot (Cutefish-Quellen eingetragen, deb + deb-src) ausführen:  bash build.sh [arbeitsordner]
set -e
HERE=$(cd "$(dirname "$0")" && pwd); W=${1:-/build/cfs}
rm -rf "$W" && mkdir -p "$W" && cd "$W"
apt-get source -q cutefish-settings
apt-get build-dep -y -q cutefish-settings
cd cutefish-settings-*/
mkdir -p debian/patches && cp "$HERE/rekindle-about-name.patch" debian/patches/ && echo rekindle-about-name.patch >> debian/patches/series
cp "$HERE/rekindle-cutefish-settings.pref" debian/ && echo "debian/rekindle-cutefish-settings.pref etc/apt/preferences.d/" >> debian/install
V=$(dpkg-parsechangelog -S Version)
{ printf 'cutefish-settings (%s+rekindle1) unstable; urgency=medium\n\n  * Rekindle: About zeigt den Systemnamen aus os-release; apt-Pin auf diese Fassung.\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' "$V" "$(date -R)"; cat debian/changelog; } > debian/changelog.new && mv debian/changelog.new debian/changelog
dpkg-buildpackage -us -uc -b
ls -1 ../*.deb
