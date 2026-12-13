#!/bin/bash
# Rekindle: Quellpaket (.dsc) eines eingefrorenen Cutefish-Pakets aus Git erzeugen, ohne das Cutefish-Archiv.
#   tools/cutefish-source-from-git.sh <paket> [ausgabeordner]      z. B. cutefish-filemanager
# Version und Upstream-Commit aus packages/cutefish-freeze/FREEZE.txt (überschreibbar: VER=… davor),
# debian/ aus github.com/cutefishos/packaging, Stand zur Zeit des Cutefish-Builds (+ciJJJJMMTThhmmss).
# Danach z. B.:  sudo bash packages/<paket>/build.sh <ausgabeordner> <arbeitsordner>
# Braucht: git, xz-utils, dpkg-dev.
set -euo pipefail
PKG=${1:?Paketname, z. B. cutefish-filemanager}
REPO=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(realpath -m "${2:-$HOME/rekindle-build/src-$PKG}")
VER=${VER:-$(awk -v p="$PKG" '$1==p{print $2}' "$REPO/packages/cutefish-freeze/FREEZE.txt")}
[ -n "$VER" ] || { echo "$PKG steht nicht in FREEZE.txt; Version mit VER=… angeben" >&2; exit 1; }
UPV=${VER%-*}          # 1.0~git20261207120608.4f5554f
COMMIT=${UPV##*.}      # 4f5554f
CI=${VER##*+ci}        # 20261208060012
BEFORE="${CI:0:4}-${CI:4:2}-${CI:6:2} ${CI:8:2}:${CI:10:2}:${CI:12:2} +0000"

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "== Packaging (Stand vor $BEFORE)"
git clone -q --filter=blob:none https://github.com/cutefishos/packaging.git "$T/packaging"
PREV=$(git -C "$T/packaging" rev-list -1 --before="$BEFORE" HEAD)
git -C "$T/packaging" checkout -q "$PREV"
CONTROL=$(grep -lx "Source: $PKG" "$T"/packaging/debian/*/debian/control | head -1)
[ -n "$CONTROL" ] || { echo "Kein Packaging für $PKG gefunden" >&2; exit 1; }
DEB=$(dirname "$CONTROL")
UPSTREAM=$(sed -n 's/^Homepage: //p' "$CONTROL")

echo "== $UPSTREAM @ $COMMIT"
git clone -q --filter=blob:none --no-checkout "$UPSTREAM" "$T/src"
mkdir -p "$OUT"; rm -f "$OUT/${PKG}"_*
git -C "$T/src" archive --prefix="$PKG-$UPV/" "$COMMIT" | xz -T0 > "$T/${PKG}_$UPV.orig.tar.xz"
tar -C "$T" -xf "$T/${PKG}_$UPV.orig.tar.xz"
cp -r "$DEB" "$T/$PKG-$UPV/debian"
{ printf '%s (%s) unstable; urgency=medium\n\n  * Eingefrorener Cutefish-Stand, aus Git gebaut (Rekindle, packaging %s).\n\n -- Rekindle OS <190751654+halvar20000@users.noreply.github.com>  %s\n\n' \
    "$PKG" "$VER" "${PREV:0:7}" "$(date -R)"; cat "$DEB/changelog"; } > "$T/$PKG-$UPV/debian/changelog"
(cd "$T" && dpkg-source -q -b "$PKG-$UPV" >/dev/null && mv "${PKG}"_* "$OUT/")
echo "Quellpaket: $(ls "$OUT"/*.dsc)"
