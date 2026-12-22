#!/bin/sh
# Rekindle: aktuelles rclone (MIT, github.com/rclone/rclone) als fertiges Release-.deb holen.
# Debian 13 hat nur rclone 1.60 – ohne iCloud-Backend. rekindle-icloud braucht >= 1.76.
#   sh packages/rclone/fetch.sh [zielordner]   (Standard: testing/pkg, von dort nimmt tools/apt-publish.sh es mit)
# Prüft die SHA-256-Summe gegen den hier eingetragenen Wert. Neue Version: VER und SHA anpassen
# (SHA aus https://github.com/rclone/rclone/releases/download/v$VER/SHA256SUMS, Zeile ...-linux-amd64.deb).
set -eu
VER=1.76.1
SHA=4518e2fe43af85d241153f03e85e0fc16f52d89c07425fc500cfa23b8b59d108
REPO=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${1:-$REPO/testing/pkg}
DEB=rclone-v$VER-linux-amd64.deb
mkdir -p "$OUT"
cd "$OUT"
[ -f "$DEB" ] || curl -fL --retry 3 -o "$DEB.part" "https://github.com/rclone/rclone/releases/download/v$VER/$DEB"
[ -f "$DEB.part" ] && mv "$DEB.part" "$DEB"
echo "$SHA  $DEB" | sha256sum -c -
echo "$OUT/$DEB"
