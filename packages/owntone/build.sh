#!/bin/bash
# Baut OwnTone (GPL-2.0, github.com/owntone/owntone-server) als Debian-Paket
# für Rekindle. Läuft im trixie-chroot:
#   bash build.sh <arbeitsverzeichnis>
# Lädt den Release-Tarball, prüft SHA-256, legt debian/ dazu und baut.
set -euo pipefail
VER=29.4
SHA=124f22ede1ab6c5ee256feb4b3a75443e1c15e447829632befe309db2a3bed8c
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${1:?Arbeitsverzeichnis}
mkdir -p "$OUT" && cd "$OUT"
[ -f owntone_$VER.orig.tar.xz ] || curl -fsSL -o owntone_$VER.orig.tar.xz \
    https://github.com/owntone/owntone-server/releases/download/$VER/owntone-$VER.tar.xz
echo "$SHA  owntone_$VER.orig.tar.xz" | sha256sum -c -
rm -rf owntone-$VER && tar xf owntone_$VER.orig.tar.xz
cp -a "$HERE/debian" owntone-$VER/
cd owntone-$VER
apt-get build-dep -y ./ >/dev/null
dpkg-buildpackage -b -us -uc -j"$(nproc)"
