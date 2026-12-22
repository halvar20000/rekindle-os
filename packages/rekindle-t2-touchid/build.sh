#!/bin/bash
# Baut t2-touchid und t2-services-common (KaiT2en, GPL-3.0-or-later) als Debian-Pakete.
# Aufruf als normaler Benutzer:  bash packages/rekindle-t2-touchid/build.sh [ausgabeordner]
# Braucht: git, debhelper, python3, cargo + rustc >= 1.89 (trixie-backports oder rustup), Internet.
set -euo pipefail

REPO=https://github.com/kaiT2en/KaiT2en-Fedora.git
COMMIT=1cda9f9dd576accd71a20a077f04daf7d9f30f8b   # Stand 14.12.2026, auf MacBookPro16,2 getestet
VERSION=0.1.0
OUT=$(realpath -m "${1:-$PWD/t2-touchid-debs}")

need_rust=1.89
have=$(rustc --version 2>/dev/null | awk '{print $2}')
if [ -z "$have" ] || ! printf '%s\n%s\n' "$need_rust" "$have" | sort -V -C; then
    echo "rustc ${have:-fehlt} ist zu alt, gebraucht wird >= $need_rust." >&2
    echo "Abhilfe: sudo apt install -t trixie-backports cargo rustc   (oder rustup)" >&2
    exit 1
fi
for tool in git dpkg-buildpackage dh python3 cargo; do
    command -v "$tool" >/dev/null || { echo "Es fehlt: $tool (sudo apt install git debhelper python3)" >&2; exit 1; }
done

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
git clone -q "$REPO" "$WORK/up"
git -C "$WORK/up" checkout -q "$COMMIT"

# Quellbaum nach shared/packaging/README.md: LICENSE*, packaging/lifecycle, t2-services
SRC="$WORK/t2-services-$VERSION"
mkdir -p "$SRC/packaging"
cp -a "$WORK/up/LICENSE" "$WORK/up/LICENSING.md" "$WORK/up/LICENSES" "$SRC/"
cp -a "$WORK/up/packaging/lifecycle" "$SRC/packaging/"
cp -a "$WORK/up/t2-services" "$SRC/"
find "$SRC" -name target -type d -prune -exec rm -rf {} +
# Rust-Abhängigkeiten einbetten, damit der Paketbau offline (--frozen) läuft
( cd "$SRC" && mkdir -p .cargo &&
  cargo vendor --locked --manifest-path t2-services/t2-touchid/Cargo.toml vendor > .cargo/config.toml )
tar -C "$WORK" -czf "$WORK/orig.tar.gz" "t2-services-$VERSION"

mkdir -p "$OUT"
for pair in t2-services-common:shared t2-touchid:t2-touchid; do
    pkg=${pair%%:*} dir=${pair#*:}
    mkdir -p "$WORK/build-$pkg"
    cp "$WORK/orig.tar.gz" "$WORK/build-$pkg/${pkg}_${VERSION}.orig.tar.gz"
    tar -C "$WORK/build-$pkg" -xzf "$WORK/orig.tar.gz"
    tree="$WORK/build-$pkg/t2-services-$VERSION"
    cp -a "$tree/t2-services/$dir/packaging/debian" "$tree/debian"
    echo "== Baue $pkg"
    # -d: cargo/rustc kommen ggf. aus rustup, Version oben geprüft
    ( cd "$tree" && dpkg-buildpackage -us -uc -b -d )
    cp "$WORK/build-$pkg"/*.deb "$OUT/"
done
echo
echo "Fertig. Pakete in $OUT:"
ls -1 "$OUT"/*.deb
echo "Installieren: sudo apt install $OUT/t2-services-common_*.deb $OUT/t2-touchid_*.deb"
